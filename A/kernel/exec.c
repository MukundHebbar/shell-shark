#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include "elf.h"
#include "fs.h"
#include "file.h"
#include "stat.h"

/* static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    int perm = 0;
    if(flags & 0x1)
      perm = PTE_X;
    if(flags & 0x2)
      perm |= PTE_W;
    return perm;
}
 */
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
  char *s, *last;
  int i, off;
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();

  begin_op();

  // Open the executable file.
  if((ip = namei(path)) == 0){
    end_op();
    return -1;
  }
  ilock(ip);

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    goto bad;

  if((pagetable = proc_pagetable(p)) == 0)
    goto bad;

  // Record executable metadata for lazy-loading.
  // We still scan program headers to determine the overall address space size (sz),
  // but do not allocate or load program pages here. Pages will be loaded on demand
  // by vmfault().
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
      continue;
    if(ph.memsz < ph.filesz)
      goto bad;
    if(ph.vaddr + ph.memsz < ph.vaddr)
      goto bad;
    if(ph.vaddr % PGSIZE != 0)
      goto bad;
    // Do not allocate physical pages for program segments here.
    // Just increase sz to cover the segment so that accesses later trigger vmfault.
    if(ph.vaddr + ph.memsz > sz)
      sz = ph.vaddr + ph.memsz;
  }

  // Keep a reference to the executable inode and store program-header metadata
  // so vmfault() can load pages from the executable on demand.
  // Release any previous exec reference first.
  if (p->exec)
    iput(p->exec);
  p->exec = idup(ip);
  p->elf_entry = elf.entry;
  p->elf_phoff = elf.phoff;
  p->elf_phnum = elf.phnum;

  // We can release and put the original locked inode; idup kept a reference.
  iunlockput(ip);
  end_op();
  ip = 0;

  p = myproc();
  uint64 oldsz = p->sz;

  // Allocate some pages at the next page boundary.
  // Make the first inaccessible as a stack guard.
  // Use the rest as the user stack.
  sz = PGROUNDUP(sz);
  uint64 sz1;
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    goto bad;
  sz = sz1;
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
  sp = sz;
  stackbase = sp - USERSTACK*PGSIZE;

  // Copy argument strings into new stack, remember their
  // addresses in ustack[].
  for(argc = 0; argv[argc]; argc++) {
    if(argc >= MAXARG)
      goto bad;
    sp -= strlen(argv[argc]) + 1;
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    if(sp < stackbase)
      goto bad;
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
      goto bad;
    ustack[argc] = sp;
  }
  ustack[argc] = 0;

  // push a copy of ustack[], the array of argv[] pointers.
  sp -= (argc+1) * sizeof(uint64);
  sp -= sp % 16;
  if(sp < stackbase)
    goto bad;
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    goto bad;

  // a0 and a1 contain arguments to user main(argc, argv)
  // argc is returned via the system call return
  // value, which goes in a0.
  p->trapframe->a1 = sp;

  // Save program name for debugging.
  for(last=s=path; *s; s++)
    if(*s == '/')
      last = s+1;
  safestrcpy(p->name, last, sizeof(p->name));
    
  // Commit to the user image.
  oldpagetable = p->pagetable;
  p->pagetable = pagetable;
  p->sz = sz;
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
  p->trapframe->sp = sp; // initial stack pointer

  // Compute text/data ranges and heap/start for auditing and record in proc.
  uint64 text_start = (uint64)-1, text_end = 0;
  uint64 data_start = (uint64)-1, data_end = 0;
  uint64 prog_end = 0;
  if (p->exec) {
    struct proghdr ph;
    ilock(p->exec);
    for (int i = 0; i < p->elf_phnum; i++) {
      if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
          != sizeof(ph))
        break;
      if (ph.type != ELF_PROG_LOAD)
        continue;
      uint64 seg_start = ph.vaddr;
      uint64 seg_end = ph.vaddr + ph.memsz;
      if (ph.flags & ELF_PROG_FLAG_EXEC) {
        if (text_start == (uint64)-1 || seg_start < text_start) text_start = seg_start;
        if (seg_end > text_end) text_end = seg_end;
      }
      if (ph.flags & ELF_PROG_FLAG_WRITE) {
        if (data_start == (uint64)-1 || seg_start < data_start) data_start = seg_start;
        if (seg_end > data_end) data_end = seg_end;
      }
      if (seg_end > prog_end) prog_end = seg_end;
    }
    iunlock(p->exec);
  }
  if (text_start == (uint64)-1) text_start = 0;
  if (data_start == (uint64)-1) data_start = 0;
  uint64 heap_start = PGROUNDUP(prog_end);

  // Store in proc for later use by vm/tracing.
  p->heap_start = heap_start;
  p->stack_top = sp;

  // Auditors require exact init log format.
  printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
         p->pid, text_start, text_end, data_start, data_end, heap_start, sp);

  //
  // Create a per-process swap file in the root: "/pgswpNNNNN"
  // Must succeed for exec to succeed (simple and robust).
  //
  {
    char pathsw[MAXPATH];
    char name[DIRSIZ];
    int d;
    int pid = p->pid;
    // build "/pgswp" + 5 digits
    pathsw[0] = '/'; pathsw[1] = 'p'; pathsw[2] = 'g'; pathsw[3] = 's'; pathsw[4] = 'w'; pathsw[5] = 'p';
    // fill 5 digits (leading zeros)
    int tmp = pid;
    char digs[5];
    for(d = 4; d >= 0; d--){
      digs[d] = '0' + (tmp % 10);
      tmp /= 10;
    }
    for(d = 0; d < 5; d++)
      pathsw[6 + d] = digs[d];
    pathsw[11] = 0;

    begin_op();
    struct inode *dp;
    struct inode *ipexist;
    uint off;
    if((dp = nameiparent(pathsw, name)) == 0){
      end_op();
      goto bad;
    }
    ilock(dp);

    // If a file with same name exists, remove it first.
    if((ipexist = dirlookup(dp, name, &off)) != 0){
      ilock(ipexist);
      struct dirent de;
      memset(&de, 0, sizeof(de));
      if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
        panic("exec: create_swapfile writei");
      if(ipexist->type == T_DIR){
        iunlockput(ipexist);
        iunlockput(dp);
        end_op();
        goto bad;
      }
      ipexist->nlink--;
      iupdate(ipexist);
      iunlockput(ipexist);
    }

    // allocate inode for swap file
    struct inode *swi = ialloc(dp->dev, T_FILE);
    if(swi == 0){
      iunlockput(dp);
      end_op();
      goto bad;
    }
    ilock(swi);
    swi->nlink = 1;
    iupdate(swi);

    if(dirlink(dp, name, swi->inum) < 0){
      // failure - undo
      swi->nlink = 0;
      iupdate(swi);
      iunlockput(swi);
      iunlockput(dp);
      end_op();
      goto bad;
    }
    iunlockput(dp);

    // store reference in process (keep inode referenced)
    p->swapfile = swi;
    // unlock the inode but keep reference
    iunlock(swi);
    end_op();
  }

  proc_freepagetable(oldpagetable, oldsz);

  return argc; // this ends up in a0, the first argument to main(argc, argv)

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    end_op();
  }
  return -1;
}

// Load an ELF program segment into pagetable at virtual address va.
// va must be page-aligned
// and the pages from va to va+sz must already be mapped.
// Returns 0 on success, -1 on failure.
/*static int
loadseg(pagetable_t pagetable, uint64 va, struct inode *ip, uint offset, uint sz)
{
  uint i, n;
  uint64 pa;

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
      return -1;
  }
  
  return 0;
} */
