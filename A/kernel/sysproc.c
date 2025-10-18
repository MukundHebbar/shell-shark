#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"
#include "memstat.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0;  // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if(t == SBRK_EAGER || n < 0) {
    if(growproc(n) < 0) {
      return -1;
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
      return -1;
    if(addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if(n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64
sys_memstat(void)
{
  uint64 addr;
  struct proc *p = myproc();
  struct proc_mem_stat info;
  
  // Get the user-space address where to copy the result
  argaddr(0, &addr);
  
  // Initialize the structure
  info.pid = p->pid;
  info.num_pages_total = 0;
  info.num_resident_pages = 0;
  info.num_swapped_pages = 0;
  info.next_fifo_seq = p->seq_counter + 1;
  
  // Calculate total number of pages from 0 to p->sz
  uint64 total_pages = PGROUNDUP(p->sz) / PGSIZE;
  info.num_pages_total = (int)total_pages;
  
  // Iterate through all virtual pages and collect information
  int page_idx = 0;
  for (uint64 va = 0; va < p->sz && page_idx < MAX_PAGES_INFO; va += PGSIZE) {
    pte_t *pte = walk(p->pagetable, va, 0);
    
    // Initialize page_stat entry
    info.pages[page_idx].va = (uint)va;
    info.pages[page_idx].is_dirty = 0;
    info.pages[page_idx].seq = -1;
    info.pages[page_idx].swap_slot = -1;
    
    if (pte == 0) {
      // No PTE allocated - page is unmapped
      info.pages[page_idx].state = UNMAPPED;
    } else if (*pte & PTE_V) {
      // Page is valid (resident in memory)
      info.pages[page_idx].state = RESIDENT;
      info.num_resident_pages++;
      
      // Check if dirty bit is set
      if (*pte & PTE_D) {
        info.pages[page_idx].is_dirty = 1;
      }
      
      // Find the sequence number from the FIFO queue
      // Search through the circular FIFO buffer between head and tail
      acquire(&p->lock);
      int count = 0;
      int idx = p->fifo_head;
      while (idx != p->fifo_tail && count < SWAP_SLOTS) {
        if (p->swap_fifo[idx] == va) {
          info.pages[page_idx].seq = (int)p->seqmap[idx];
          break;
        }
        idx = (idx + 1) % SWAP_SLOTS;
        count++;
      }
      release(&p->lock);
      
    } else if (PTE_IS_SWAPPED(*pte)) {
      // Page is swapped out
      info.pages[page_idx].state = SWAPPED;
      info.num_swapped_pages++;
      info.pages[page_idx].swap_slot = (int)PTE2SWAP_SLOT(*pte);
      
      // Swapped pages can still have dirty bit preserved in PTE flags
      if (*pte & PTE_D) {
        info.pages[page_idx].is_dirty = 1;
      }
    } else {
      // PTE exists but is neither valid nor swapped - unmapped
      info.pages[page_idx].state = UNMAPPED;
    }
    
    page_idx++;
  }
  
  // Copy the result to user space
  if (copyout(p->pagetable, addr, (char *)&info, sizeof(info)) < 0) {
    return -1;
  }
  
  return 0;
}
