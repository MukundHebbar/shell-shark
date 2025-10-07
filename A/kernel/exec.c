#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include "elf.h"

//static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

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

//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
  char *s, *last;
  int i, off;
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase, oldsz = 0;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable = 0;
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

  // Record program segments for lazy loading; do not allocate pages now.
  p->nsegs = 0;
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
    if(p->nsegs >= 16)
      goto bad;
    p->segs[p->nsegs].vaddr = ph.vaddr;
    p->segs[p->nsegs].filesz = ph.filesz;
    p->segs[p->nsegs].memsz = ph.memsz;
    p->segs[p->nsegs].off = ph.off;
    p->segs[p->nsegs].flags = ph.flags;
    p->nsegs++;
    if(ph.vaddr + ph.memsz > sz)
      sz = ph.vaddr + ph.memsz;
  }
  // keep a reference to the executable inode for demand-loading.
  p->elf = idup(ip);
  iunlockput(ip);
  end_op();
  ip = 0;

  p = myproc();

  // Reserve stack region. Allocate only a guard page now and
  // leave the stack pages to be filled lazily on page faults.
  sz = PGROUNDUP(sz);
  uint64 base = sz;
  uint64 sz1;
  // allocate only the guard page at 'base'
  if((sz1 = uvmalloc(pagetable, base, base + PGSIZE, PTE_W)) == 0)
    goto bad;
  // make the guard page inaccessible to user
  uvmclear(pagetable, base);
  // compute stack top and base (same layout as before)
  sp = base + (USERSTACK+1)*PGSIZE;
  stackbase = sp - USERSTACK*PGSIZE;
  // set process size to include the reserved stack region so faults are valid
  sz = sp;
  // record stack base for lazy stack allocation on page faults
  p->stackbase = stackbase;

  // Compute text/data ranges for INIT-LAZYMAP log.
  uint64 text_start = (uint64)-1, text_end = 0;
  uint64 data_start = (uint64)-1, data_end = 0;
  for(i = 0; i < p->nsegs; i++){
    uint64 sv = p->segs[i].vaddr;
    uint64 se = p->segs[i].vaddr + p->segs[i].memsz;
    if(p->segs[i].flags & ELF_PROG_FLAG_EXEC){
      if(sv < text_start) text_start = sv;
      if(se > text_end) text_end = se;
    }
    if(p->segs[i].flags & ELF_PROG_FLAG_WRITE){
      if(sv < data_start) data_start = sv;
      if(se > data_end) data_end = se;
    }
  }
  if(text_start == (uint64)-1) { text_start = 0; text_end = 0; }
  if(data_start == (uint64)-1) { data_start = 0; data_end = 0; }

  // Log initial lazy-mapping layout for the process
  printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
         p->pid, text_start, text_end, data_start, data_end, base, sp);

  // Assign the new pagetable to the process so vmfault/copyout
  // see the correct pagetable and size while we build the stack.
  oldpagetable = p->pagetable;
  oldsz = p->sz;
  p->pagetable = pagetable;
  p->sz = sz;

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
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
  p->trapframe->sp = sp; // initial stack pointer
  proc_freepagetable(oldpagetable, oldsz);

  return argc; // this ends up in a0, the first argument to main(argc, argv)

 bad:
  if(pagetable) {
    // if we already installed the pagetable on the proc, restore previous state
    if(p->pagetable == pagetable) {
      p->pagetable = oldpagetable;
      p->sz = oldsz;
    }
    proc_freepagetable(pagetable, sz);
  }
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
/** static int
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
}
*/