// Memory statistics system call definitions

#ifndef _MEMSTAT_H_
#define _MEMSTAT_H_

#include "types.h"

#define MAX_PAGES_INFO 128 // Max pages to report per syscall

// Page states
#define UNMAPPED 0 
#define RESIDENT 1 
#define SWAPPED  2

struct page_stat {
  uint va;       // Virtual address of the page
  int state;     // UNMAPPED, RESIDENT, or SWAPPED
  int is_dirty;  // 1 if page has been written to (PTE_D set), 0 otherwise
  int seq;       // Sequence number when page became resident (FIFO order)
  int swap_slot; // Swap slot ID if swapped, -1 otherwise
};

struct proc_mem_stat {
  int pid;                  // Process ID
  int num_pages_total;      // Total virtual pages (from 0 to proc->sz)
  int num_resident_pages;   // Number of pages currently in physical memory
  int num_swapped_pages;    // Number of pages currently swapped out
  int next_fifo_seq;        // Next sequence number to be assigned
  struct page_stat pages[MAX_PAGES_INFO];  // Array of page information
};

#endif // _MEMSTAT_H_