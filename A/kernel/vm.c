#include "param.h"
#include "types.h"
#include "memlayout.h"
#include "elf.h"
#include "riscv.h"
#include "defs.h"
#include "spinlock.h"
#include "proc.h"
#include "fs.h"

uint64
fifo_enqueue(struct proc *p, uint64 va);


/*
 * the kernel's page table.
 */
pagetable_t kernel_pagetable;

extern char etext[];  // kernel.ld sets this to end of kernel code.

extern char trampoline[]; // trampoline.S

// Make a direct-map page table for the kernel.
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t) kalloc();
  memset(kpgtbl, 0, PGSIZE);

  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);

  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);

  // map kernel text executable and read-only.
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);

  // map kernel data and the physical RAM we'll make use of.
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);

  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);

  // allocate and map a kernel stack for each process.
  proc_mapstacks(kpgtbl);
  
  return kpgtbl;
}

// add a mapping to the kernel page table.
// only used when booting.
// does not flush TLB or enable paging.
void
kvmmap(pagetable_t kpgtbl, uint64 va, uint64 pa, uint64 sz, int perm)
{
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    panic("kvmmap");
}

// Initialize the kernel_pagetable, shared by all CPUs.
void
kvminit(void)
{
  kernel_pagetable = kvmmake();
}

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));

  // flush stale entries from the TLB.
  sfence_vma();
}

// Return the address of the PTE in page table pagetable
// that corresponds to virtual address va.  If alloc!=0,
// create any required page-table pages.
//
// The risc-v Sv39 scheme has three levels of page-table
// pages. A page-table page contains 512 64-bit PTEs.
// A 64-bit virtual address is split into five fields:
//   39..63 -- must be zero.
//   30..38 -- 9 bits of level-2 index.
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
  if(va >= MAXVA)
    panic("walk");

  for(int level = 2; level > 0; level--) {
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
}

// Look up a virtual address, return the physical address,
// or 0 if not mapped.
// Can only be used to look up user pages.
uint64
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    return 0;

  pte = walk(pagetable, va, 0);
  if(pte == 0)
    return 0;
  if((*pte & PTE_V) == 0)
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}

// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa.
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    panic("mappages: size not aligned");

  if(size == 0)
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
      return -1;
    // Only panic if trying to remap a valid (resident) page
    // Allow mapping over a swapped PTE (PTE_S set, PTE_V clear)
    if(*pte & PTE_V) {
      // PTE is valid - this is a real remap, panic
      panic("mappages: remap");
    }
    // If PTE was swapped (!PTE_V but has other bits), we can overwrite it
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    pa += PGSIZE;
  }
  return 0;
}

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
  if(pagetable == 0)
    return 0;
  memset(pagetable, 0, PGSIZE);
  return pagetable;
}

// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
      continue;   
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}

// Allocate PTEs and physical memory to grow a process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
uint64
uvmalloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
{
  char *mem;
  uint64 a;
  struct proc *p = myproc();

  if(newsz < oldsz)
    return oldsz;

  oldsz = PGROUNDUP(oldsz);
  for(a = oldsz; a < newsz; a += PGSIZE){
    mem = kalloc();
    if(mem == 0){
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    memset(mem, 0, PGSIZE);
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
      kfree(mem);
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    // Add the page to FIFO queue and log it as resident
    if (p) {
      fifo_enqueue(p, a);
    }
  }
  return newsz;
}

// Deallocate user pages to bring the process size from oldsz to
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
  if(newsz >= oldsz)
    return oldsz;

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if(pte & PTE_V){
      panic("freewalk: leaf");
    }
  }
  kfree((void*)pagetable);
}

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
  if(sz > 0)
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
}

// Given a parent process's page table, copy
// its memory into a child's page table.
// Copies both the page table and the
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int
uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    if((pte = walk(old, i, 0)) == 0)
      continue;   // page table entry hasn't been allocated
    if((*pte & PTE_V) == 0)
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
      kfree(mem);
      goto err;
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
  return -1;
}

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
  if(pte == 0)
    panic("uvmclear");
  // For guard pages, completely clear the PTE to make it unmapped
  // This prevents the "mappages: remap" panic when vmfault tries to allocate
  *pte = 0;
}

// Copy from kernel to user.
// Copy len bytes from src to virtual address dstva in a given page table.
// Return 0 on success, -1 on error.
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while(len > 0){
    va0 = PGROUNDDOWN(dstva);
    if(va0 >= MAXVA)
      return -1;
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0) {
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
        return -1;
      }
    }

    pte = walk(pagetable, va0, 0);
    // forbid copyout over read-only user text pages.
    if((*pte & PTE_W) == 0)
      return -1;
      
    n = PGSIZE - (dstva - va0);
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);

    len -= n;
    src += n;
    dstva = va0 + PGSIZE;
  }
  return 0;
}

// Copy from user to kernel.
// Copy len bytes to dst from virtual address srcva in a given page table.
// Return 0 on success, -1 on error.
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    va0 = PGROUNDDOWN(srcva);
    if(va0 >= MAXVA)
      return -1;
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0) {
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
        return -1;
      }
    }
    n = PGSIZE - (srcva - va0);
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);

    len -= n;
    dst += n;
    srcva = va0 + PGSIZE;
  }
  return 0;
}

// Copy a null-terminated string from user to kernel.
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    va0 = PGROUNDDOWN(srcva);
    if(va0 >= MAXVA)
      return -1;
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    if(n > max)
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
        got_null = 1;
        break;
      } else {
        *dst = *p;
      }
      --n;
      --max;
      p++;
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    return 0;
  } else {
    return -1;
  }
}

//helper to read the swap slot 
int
read_swap_slot(struct proc *p, int slot, char *kpa)
{
  if (p == 0 || p->swapfile == 0)
    return -1;
  ilock(p->swapfile);
  int r = readi(p->swapfile, 0, (uint64)kpa, ((uint64)slot) * PGSIZE, PGSIZE);
  iunlock(p->swapfile);
  return (r == PGSIZE) ? 0 : -1;
}



// allocate and map user memory if process is referencing a page
// that was lazily allocated in sys_sbrk().
// returns 0 if va is invalid or already mapped, or if
// out of physical memory, and physical address if successful.
uint64
vmfault(pagetable_t pagetable, uint64 va, int read)
{
  // read: 0 = generic (copyin/copyout), 1 = load fault, 2 = instruction fault
  uint64 mem;
  struct proc *p = myproc();

  // Normalize address to page boundary first.
  va = PGROUNDDOWN(va);

  // Reject addresses >= MAXVA immediately
  if(va >= MAXVA)
    return 0;

  // Always log the pagefault event first (per auditing rules).
  const char *access = (read == 2) ? "exec" : ((read == 1) ? "read" : "write");
  const char *cause = "heap"; // default, refine below

  // If PTE exists and marks swapped, that's a swap cause.
  pte_t *maybe_pte = walk(pagetable, va, 0);
  if (maybe_pte && PTE_IS_SWAPPED(*maybe_pte)) {
    cause = "swap";
  } else {
    // Check if this is within the stack region (for cause determination only)
    // Use the recorded p->stack_top (set by exec) rather than p->sz which may be
    // modified by sbrk/grow and would wrongly move the guard page. Stack region is:
    //   guard page = [stack_top - (USERSTACK+1)*PGSIZE, stack_top - USERSTACK*PGSIZE)
    //   valid stack = [stack_top - USERSTACK*PGSIZE, stack_top)
    if (p->stack_top > 0 && p->stack_top > (USERSTACK+1)*PGSIZE) {
      uint64 stack_guard = p->stack_top - (USERSTACK+1)*PGSIZE;
      uint64 stack_top = p->stack_top;
      
      // Check if fault is on the guard page itself
      if (va >= stack_guard && va < (stack_guard + PGSIZE)) {
        // This is the guard page - reject access
        printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access);
        return 0;
      }
      
      // Valid stack pages are from (guard + PGSIZE) to stack_top
      if (va >= (stack_guard + PGSIZE) && va < stack_top) {
        cause = "stack";
      }
    }
    
    // Check executable segments for exec-causes
    if (read == 2 && p->exec) {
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
        if (va >= seg_start && va < seg_end) {
          cause = "exec";
          break;
        }
      }
      iunlock(p->exec);
    }
  }

  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s p->sz=0x%lx\n", p->pid, va, access, cause, p->sz);

  // Check bounds: reject if outside heap or stack regions.
  // Allow accesses within the heap [0, p->sz) OR within the stack region recorded in p->stack_top.
  int in_stack = 0;
  if (p->stack_top > 0 && p->stack_top > (USERSTACK+1)*PGSIZE) {
    uint64 stack_guard = p->stack_top - (USERSTACK+1)*PGSIZE;
    uint64 stack_start = stack_guard + PGSIZE;
    uint64 stack_end = p->stack_top;
    if (va >= stack_start && va < stack_end) {
      in_stack = 1;
    }
  }
  if (va >= p->sz && !in_stack) {
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s (va >= p->sz=0x%lx)\n", p->pid, va, access, p->sz);
    return 0;
  }

  // Helper forward declarations (local static functions are below).
  extern int swap_slot_alloc(struct proc *p);
  extern void swap_slot_free(struct proc *p, int slot);

  // If there's an existing PTE, inspect it.
  pte_t *pte = walk(pagetable, va, 0);
  if (pte && (*pte & PTE_V) && (*pte & PTE_U)) {
    uint64 pa = PTE2PA(*pte);

    // If this is an instruction fetch fault but the page lacks X,
    // and the page belongs to an ELF loadable segment, try to populate
    // the page from the executable and set execute permission.
    if (read == 2 && ((*pte & PTE_X) == 0)) {
      if (p->exec) {
        struct proghdr ph;
        ilock(p->exec);
        for (int i = 0; i < p->elf_phnum; i++) {
          if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
              != sizeof(ph)) {
            // couldn't read program header; stop scanning
            iunlock(p->exec);
            break;
          }
          if (ph.type != ELF_PROG_LOAD)
            continue;
          uint64 seg_start = ph.vaddr;
          uint64 seg_end = ph.vaddr + ph.memsz;
          if (va >= seg_start && va < seg_end) {
            // This page belongs to the segment. Read file-backed bytes into the
            // existing physical page, then update the PTE flags to include X.
            char *kpa = (char*)pa;
            // zero before reading just in case
            memset(kpa, 0, PGSIZE);

            uint64 page_offset_in_seg = va - ph.vaddr;
            uint64 file_bytes_remaining = 0;
            if (ph.filesz > page_offset_in_seg)
              file_bytes_remaining = ph.filesz - page_offset_in_seg;
            uint64 n = file_bytes_remaining < PGSIZE ? file_bytes_remaining : PGSIZE;
            if (n > 0) {
              uint64 file_off = ph.off + page_offset_in_seg;
              if (readi(p->exec, 0, (uint64)kpa, file_off, n) != n) {
                iunlock(p->exec);
                return 0;
              }
            }

            int perm = PTE_U | PTE_R;
            if (ph.flags & ELF_PROG_FLAG_EXEC) perm |= PTE_X;
            if (ph.flags & ELF_PROG_FLAG_WRITE) perm |= PTE_W;

            // Update PTE atomically to include execute (and other) permissions.
            *pte = PA2PTE(pa) | perm | PTE_V;
            iunlock(p->exec);
            // Ensure TLB coherence then record this resident page in FIFO.
            sfence_vma();
            // Log LOADEXEC before making resident
            printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
            fifo_enqueue(p, va);
            return pa;
          }
        }
        iunlock(p->exec);
      }
      // Not part of executable segment or couldn't make executable.
      return 0;
    }

    // Already mapped and suitable for access.
    return PTE2PA(*pte);
  }

  // If PTE exists and marks swapped, bring it back from the swapfile.
  if (pte && PTE_IS_SWAPPED(*pte)) {
    int slot = (int)PTE2SWAP_SLOT(*pte);

    // Allocate physical memory (evict if necessary).
    mem = (uint64)kalloc();
    if (mem == 0) {
      // Memory full: log and try eviction
      printf("[pid %d] MEMFULL\n", p->pid);
      // The eviction code may perform disk I/O and sleep; enable interrupts
      // so that device interrupts and wakeups can proceed while we block.
      intr_on();
      extern uint64 evict_one_page(struct proc *p);
      mem = evict_one_page(p);
      intr_off();

      if (mem == 0)
        return 0;
    }

    // The following read from the swapfile may sleep while waiting for disk I/O.
    // Enable interrupts around it to allow the disk interrupt handler to run.
    intr_on();
    int read_ok = read_swap_slot(p, slot, (char*)mem);
    intr_off();
    if (read_ok != 0) {
      // read failed -> release frame and fail the fault.
      kfree((void*)mem);
      return 0;
    }

    // Capture permission bits stored in the swapped PTE.
    int perm = PTE_FLAGS(*pte) & (PTE_U | PTE_R | PTE_W | PTE_X);

    // Atomically install PTE while guarding against races on pte changes.
    acquire(&p->lock);
    // Re-check that the PTE still refers to the same swap slot.
    if (!PTE_IS_SWAPPED(*pte) || (int)PTE2SWAP_SLOT(*pte) != slot) {
      // Mapping changed concurrently; do not install. Release and fail so caller may retry.
      release(&p->lock);
      kfree((void*)mem);
      return 0;
    }
    // Install the PTE as a valid mapping to the physical page and clear A/D bits.
    *pte = PA2PTE(mem) | perm | PTE_V;
    *pte &= ~((pte_t)PTE_A | (pte_t)PTE_D);
    release(&p->lock);

    // Free the swap slot now that the page is resident.
    swap_slot_free(p, slot);

    // Log swapin before making resident
    printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, slot);

    // Ensure TLB coherence then record this resident page in FIFO.
    sfence_vma();
    fifo_enqueue(p, va);
    return mem;
  }

  // Not mapped yet. If instruction fault, only satisfy it if the page is part
  // of an ELF loadable segment; do not create anon executable pages.
  if (p->exec) {
    struct proghdr ph;
    ilock(p->exec);
    for (int i = 0; i < p->elf_phnum; i++) {
      if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
          != sizeof(ph)) {
        // couldn't read program header; stop scanning
        iunlock(p->exec);
        break;
      }
      if (ph.type != ELF_PROG_LOAD)
        continue;
      uint64 seg_start = ph.vaddr;
      uint64 seg_end = ph.vaddr + ph.memsz;
      if (va >= seg_start && va < seg_end) {
        // This page belongs to the segment. Allocate a physical page and read file bytes.
        mem = (uint64)kalloc();
        if (mem == 0) {
          // Memory full: log and try eviction
          printf("[pid %d] MEMFULL\n", p->pid);
          iunlock(p->exec);
          // try eviction
          extern uint64 evict_one_page(struct proc *p);
          mem = evict_one_page(p);
          if (mem == 0)
            return 0;
        }
        memset((void*)mem, 0, PGSIZE);

        uint64 page_offset_in_seg = va - ph.vaddr;
        uint64 file_bytes_remaining = 0;
        if (ph.filesz > page_offset_in_seg)
          file_bytes_remaining = ph.filesz - page_offset_in_seg;
        uint64 n = file_bytes_remaining < PGSIZE ? file_bytes_remaining : PGSIZE;
        if (n > 0) {
          uint64 file_off = ph.off + page_offset_in_seg;
          if (readi(p->exec, 0, mem, file_off, n) != n) {
            kfree((void*)mem);
            iunlock(p->exec);
            return 0;
          }
        }

        int perm = PTE_U | PTE_R;
        if (ph.flags & ELF_PROG_FLAG_EXEC) perm |= PTE_X;
        if (ph.flags & ELF_PROG_FLAG_WRITE) perm |= PTE_W;

        if (mappages(pagetable, va, PGSIZE, mem, perm) != 0) {
          kfree((void*)mem);
          iunlock(p->exec);
          return 0;
        }
        iunlock(p->exec);
        // Log LOADEXEC before enqueue
        printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
        // enqueue into FIFO
        fifo_enqueue(p, va);
        return mem;
      }
    }
    iunlock(p->exec);
  }

  // Fallback: anonymous zero page for heap loads/stores only.
  // Instruction fetch faults should not reach here (handled above).
  mem = (uint64) kalloc();
  if(mem == 0) {
    // Memory full: log and try eviction
    printf("[pid %d] MEMFULL\n", p->pid);
    // try to evict one page from this process (FIFO)
    extern uint64 evict_one_page(struct proc *p);
    mem = evict_one_page(p);
    if (mem == 0)
      return 0;
  }
  memset((void *) mem, 0, PGSIZE);
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    kfree((void *)mem);
    return 0;
  }
  // Log ALLOC before enqueue
  printf("[pid %d] ALLOC va=0x%lx\n", p->pid, va);
  // enqueue into FIFO
  fifo_enqueue(p, va);
  return mem;
}

/* Helper implementations for FIFO, eviction and swap I/O */

/*
 * Enqueue virtual address va into process FIFO (arrival order).
 * Caller does not need to hold p->lock.
 */
uint64
fifo_enqueue(struct proc *p, uint64 va)
{
  if (p == 0)
    return 0;
  acquire(&p->lock);
  int idx = p->fifo_tail;
  int next = (p->fifo_tail + 1) % SWAP_SLOTS;
  if (next == p->fifo_head) {
    // full: drop oldest to make room
    p->fifo_head = (p->fifo_head + 1) % SWAP_SLOTS;
  }
  p->swap_fifo[idx] = va;
  p->seqmap[idx] = ++p->seq_counter;
  uint64 seq = p->seqmap[idx];
  p->fifo_tail = next;
  release(&p->lock);

  // Per auditing rules, every page that becomes resident must be logged.
  printf("[pid %d] RESIDENT va=0x%lx seq=%lu\n", p->pid, va, seq);
  return seq;
}

/*
 * Dequeue and return the next candidate VA for eviction in FIFO order.
 * Returns 0 if none available.
 * Caller must hold p->lock if required by callers; function acquires/releases lock itself.
 */
uint64
fifo_peek_and_advance(struct proc *p)
{
  if (p == 0)
    return 0;
  acquire(&p->lock);
  while (p->fifo_head != p->fifo_tail) {
    int idx = p->fifo_head;
    uint64 va = p->swap_fifo[idx];
    uint64 seq = p->seqmap[idx];
    p->fifo_head = (p->fifo_head + 1) % SWAP_SLOTS;
    // skip stale entries (not mapped or not resident)
    pte_t *pte = walk(p->pagetable, va, 0);
    if (pte && (*pte & PTE_V))
    {
      // record last victim sequence for logging by evict_one_page
      p->last_victim_seq = seq;
      release(&p->lock);
      return va;
    }
    // otherwise continue to next
  }
  release(&p->lock);
  return 0;
}

/*
 * Write a page to the process swap file at slot.
 * Returns 0 on success, -1 on failure.
 */
int
write_swap_slot(struct proc *p, int slot, char *kpa)
{
  if (p == 0 || p->swapfile == 0)
    return -1;

  begin_op();
  ilock(p->swapfile);
  uint64 off = ((uint64)slot) * PGSIZE;
  int w = writei(p->swapfile, 0, (uint64)kpa, off, PGSIZE);
  iunlock(p->swapfile);
  end_op();
  return (w == PGSIZE) ? 0 : -1;
}

/*
 * Read a page from the process swap file at slot into kpa.
 * Returns 0 on success, -1 on failure.
 */


/*
 * Evict one page from process p using FIFO order.
 * Returns a physical page frame address (pa) that can be reused, or 0 on failure.
 *
 * Rules:
 *  - If victim page is clean and has a valid backing in the executable segment,
 *    discard physical frame and return it for reuse.
 *  - Otherwise (dirty or no valid backing), allocate a swap slot and write the page.
 *  - If no free swap slot exists when required -> terminate process with error.
 */
uint64
evict_one_page(struct proc *p)
{
  if (p == 0)
    return 0;

  while (1) {
    uint64 va = fifo_peek_and_advance(p);
    if (va == 0)
      return 0; // no resident pages to evict

    // Log the VICTIM with sequence recorded by fifo_peek_and_advance
    printf("[pid %d] VICTIM va=0x%lx seq=%lu algo=FIFO\n", p->pid, va, p->last_victim_seq);

    pte_t *pte = walk(p->pagetable, va, 0);
    if (pte == 0 || (*pte & PTE_V) == 0)
      continue;

    uint64 pa = PTE2PA(*pte);
    int is_dirty = ((*pte & PTE_D) != 0);

    // Check if page belongs to an executable-backed segment with file bytes
    int has_exec_backing = 0;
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
        if (va >= seg_start && va < seg_end) {
          uint64 page_offset_in_seg = va - ph.vaddr;
          if (ph.filesz > page_offset_in_seg) {
            has_exec_backing = 1;
          }
          break;
        }
      }
      iunlock(p->exec);
    }

    // If clean and has exec backing, discard contents and reuse physical frame.
    if (!is_dirty && has_exec_backing) {
      // Log eviction and discard
      printf("[pid %d] EVICT  va=0x%lx state=clean\n", p->pid, va);
      printf("[pid %d] DISCARD va=0x%lx\n", p->pid, va);

      // Clear PTE and reuse pa directly (do not call kfree).
      *pte = 0;
      sfence_vma();
      return pa;
    }

    // Otherwise, must write to swap.
    // Log eviction as dirty (needs swapout)
    printf("[pid %d] EVICT  va=0x%lx state=dirty\n", p->pid, va);

    int slot = swap_slot_alloc(p);
    if (slot < 0) {
      // No free swap slots: follow required flow: SWAPFULL then KILL swap-exhausted
      printf("[pid %d] SWAPFULL\n", p->pid);
      printf("[pid %d] KILL swap-exhausted\n", p->pid);
      kexit(-1);
      return 0;
    }

    // Log SWAPOUT before performing write
    printf("[pid %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, va, slot);

    // Write the page to swap.
    if (write_swap_slot(p, slot, (char*)pa) != 0) {
      // write failed: free slot and fail
      swap_slot_free(p, slot);
      continue;
    }

    // Atomically update PTE to indicate swapped slot and clear valid.
    // Preserve user/read/write/exec permission bits so we can restore them on swap-in.
    int saved_perm = PTE_FLAGS(*pte) & (PTE_U | PTE_R | PTE_W | PTE_X);
    *pte = SWAP_SLOT2PTE(slot) | saved_perm;
    sfence_vma();

    // Return the physical page frame for reuse.
    return pa;
  }
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
  pte_t *pte = walk(pagetable, va, 0);
  if (pte == 0) {
    return 0;
  }
  if (*pte & PTE_V){
    return 1;
  }
  return 0;
}

/*
 * Swap-slot allocation helpers (first-fit) for per-process swapmap.
 * Each process has SWAP_SLOTS slots (defined via SWAPMAP_BYTES in proc.h).
 *
 * swap_slot_alloc: finds the first free bit in p->swapmap, marks it used,
 * and returns the slot index (0..SWAP_SLOTS-1) or -1 on failure.
 *
 * swap_slot_free: marks a previously allocated slot as free.
 *
 * These helpers acquire p->lock internally.
 */

int
swap_slot_alloc(struct proc *p)
{
  if(p == 0)
    return -1;

  acquire(&p->lock);
  for (int byte = 0; byte < SWAPMAP_BYTES; byte++) {
    unsigned char b = p->swapmap[byte];
    if (b != 0xFF) {
      for (int bit = 0; bit < 8; bit++) {
        unsigned char mask = 1 << bit;
        if ((p->swapmap[byte] & mask) == 0) {
          p->swapmap[byte] |= mask;
          release(&p->lock);
          return byte * 8 + bit;
        }
      }
    }
  }
  release(&p->lock);
  return -1;
}

void
swap_slot_free(struct proc *p, int slot)
{
  if(p == 0)
    return;
  if (slot < 0 || slot >= SWAP_SLOTS)
    return;

  int byte = slot / 8;
  int bit = slot % 8;
  unsigned char mask = 1 << bit;

  acquire(&p->lock);
  p->swapmap[byte] &= ~mask;
  release(&p->lock);
}
