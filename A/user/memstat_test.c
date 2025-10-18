#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/memstat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  struct proc_mem_stat info;
  
  printf("Testing memstat system call...\n");
  
  // Call memstat
  if (memstat(&info) < 0) {
    printf("memstat failed\n");
    exit(1);
  }
  
  // Print basic information
  printf("PID: %d\n", info.pid);
  printf("Total pages: %d\n", info.num_pages_total);
  printf("Resident pages: %d\n", info.num_resident_pages);
  printf("Swapped pages: %d\n", info.num_swapped_pages);
  printf("Next FIFO seq: %d\n", info.next_fifo_seq);
  
  // Print first 10 pages (or fewer if less pages exist)
  int max_pages = info.num_pages_total < 10 ? info.num_pages_total : 10;
  if (max_pages > MAX_PAGES_INFO) {
    max_pages = MAX_PAGES_INFO;
  }
  
  printf("\nFirst %d pages:\n", max_pages);
  printf("VA         State      Dirty  Seq    Swap\n");
  printf("---------- ---------- ------ ------ ----\n");
  
  for (int i = 0; i < max_pages; i++) {
    char *state_str;
    switch (info.pages[i].state) {
      case UNMAPPED: state_str = "UNMAPPED"; break;
      case RESIDENT: state_str = "RESIDENT"; break;
      case SWAPPED:  state_str = "SWAPPED "; break;
      default:       state_str = "UNKNOWN "; break;
    }
    
    printf("VA: 0x%x State: %s Dirty: %d Seq: %d Swap: %d\n",
           info.pages[i].va,
           state_str,
           info.pages[i].is_dirty,
           info.pages[i].seq,
           info.pages[i].swap_slot);
  }
  
  printf("\nmemstat test completed successfully!\n");
  exit(0);
}