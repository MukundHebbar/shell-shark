#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/memstat.h"

#define PAGE_SIZE 4096

int
main(int argc, char *argv[])
{
  printf("=== MEMORY HOG TEST - Force Swapping ===\n");
  
  int target_pages = 320;  // Try to allocate 600 KB
  
  printf("Attempting to allocate %d pages (%d KB)...\n", 
         target_pages, (target_pages * PAGE_SIZE) / 1024);
  
  char *base = sbrk(target_pages * PAGE_SIZE);
  if(base == (char*)-1){
    printf("FAIL: sbrk failed\n");
    exit(1);
  }
  
  printf("Allocated successfully, now writing to all pages...\n");
  printf("This should trigger MEMFULL and swapping...\n\n");
  
  for(int i = 0; i < target_pages; i++){
    if(i % 10 == 0){
      printf("Writing page %d/%d...\n", i, target_pages);
    }
    base[i * PAGE_SIZE] = i & 0xFF;
  }
  
  printf("\nAll pages written. Now reading back...\n");
  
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
    
    printf("0x%08x %-10s %-6d %-6d %d\n",
           info.pages[i].va,
           state_str,
           info.pages[i].is_dirty,
           info.pages[i].seq,
           info.pages[i].swap_slot);
  }
  
  printf("\nmemstat test completed successfully!\n");


  int errors = 0;
  for(int i = 0; i < target_pages; i++){
    if(i % 10 == 0){
      printf("Reading page %d/%d...\n", i, target_pages);
    }
    if(base[i * PAGE_SIZE] != (i & 0xFF)){
      printf("ERROR: Page %d corrupted!\n", i);
      errors++;
    }
  }
  
  if(errors == 0){
    printf("\n✓ SUCCESS: All %d pages correct after swapping!\n", target_pages);
  } else {
    printf("\n✗ FAIL: %d pages corrupted\n", errors);
  }
  
  printf("\nWatch the logs above for:\n");
  printf("  MEMFULL → VICTIM → EVICT → SWAPOUT\n");
  printf("  PAGEFAULT → SWAPIN → RESIDENT\n");
  
  exit(0);
}