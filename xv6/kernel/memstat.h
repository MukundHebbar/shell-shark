// Memory statistics for system call inspection
#ifndef MEMSTAT_H
#define MEMSTAT_H

#define MAX_PAGES_INFO 128  // Max pages to report per syscall

// Page states
#define UNMAPPED 0
#define RESIDENT 1
#define SWAPPED  2

struct page_stat {
  uint64 va;         // Virtual address
  int state;         // UNMAPPED, RESIDENT, or SWAPPED
  int is_dirty;      // 1 if modified, 0 if clean
  uint64 seq;        // FIFO sequence number
  int swap_slot;     // Swap slot number (-1 if not swapped)
};

struct proc_mem_stat {
  int pid;
  int num_pages_total;      // Total tracked pages
  int num_resident_pages;   // Pages currently in memory
  int num_swapped_pages;    // Pages currently in swap
  int next_fifo_seq;        // Next FIFO sequence number
  struct page_stat pages[MAX_PAGES_INFO];
};

#endif
