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
  
  // Get user pointer
  argaddr(0, &addr);
  
  // Fill in basic info
  info.pid = p->pid;
  info.num_pages_total = p->num_pages;
  info.next_fifo_seq = p->fifo_seq_counter;
  
  // Count resident and swapped pages
  info.num_resident_pages = 0;
  info.num_swapped_pages = 0;
  
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].state == 1)  // RESIDENT
      info.num_resident_pages++;
    else if(p->pages[i].state == 2)  // SWAPPED
      info.num_swapped_pages++;
  }
  
  // Copy page info (up to MAX_PAGES_INFO)
  int num_to_copy = p->num_pages < MAX_PAGES_INFO ? p->num_pages : MAX_PAGES_INFO;
  for(int i = 0; i < num_to_copy; i++) {
    info.pages[i].va = p->pages[i].va;
    info.pages[i].state = p->pages[i].state;
    info.pages[i].is_dirty = p->pages[i].dirty;
    info.pages[i].seq = p->pages[i].fifo_seq;
    info.pages[i].swap_slot = p->pages[i].swap_slot;
  }
  
  // Copy to user space
  if(copyout(p->pagetable, addr, (char *)&info, sizeof(info)) < 0)
    return -1;
  
  return 0;
}
