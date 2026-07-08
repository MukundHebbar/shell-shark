#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/memstat.h"
#include "user/user.h"

#define PAGE_SIZE 4096

int
main(int argc, char *argv[])
{
  printf("=== SWAPPING TEST ===\n\n");
  
  // Phase 1: Allocate heap pages (dirty pages)
  printf("Phase 1: Allocating heap pages...\n");
  int heap_pages = 200;
  char *heap = sbrk(heap_pages * PAGE_SIZE);
  if(heap == (char*)-1){
    printf("FAIL: sbrk failed\n");
    exit(1);
  }
  
  printf("  Writing to %d heap pages...\n", heap_pages);
  for(int i = 0; i < heap_pages; i++){
    if(i % 20 == 0){
      printf("  Writing heap page %d/%d...\n", i, heap_pages);
    }
    heap[i * PAGE_SIZE] = i & 0xFF;
  }
  printf("  ✓ %d pages written\n\n", heap_pages);
  
  // Phase 2: Trigger memory pressure and eviction
  printf("Phase 2: Allocating more pages to trigger eviction...\n");
  printf("  Watch for MEMFULL, EVICT, SWAPOUT messages\n\n");
  
  int more_pages = 200;
  char *more = sbrk(more_pages * PAGE_SIZE);
  if(more == (char*)-1){
    printf("FAIL: second sbrk failed\n");
    exit(1);
  }
  
  for(int i = 0; i < more_pages; i++){
    if(i % 20 == 0){
      printf("  Allocating page %d/%d...\n", i, more_pages);
    }
    more[i * PAGE_SIZE] = (i + 100) & 0xFF;
  }
  printf("\n  ✓ Eviction phase complete\n\n");
  
  // Phase 3: Verify data integrity
  printf("Phase 3: Verifying data integrity...\n");
  
  // Check heap pages
  printf("  Checking first allocation...\n");
  int errors = 0;
  for(int i = 0; i < heap_pages; i++){
    if(i % 50 == 0){
      printf("  Verifying heap page %d/%d...\n", i, heap_pages);
    }
    if(heap[i * PAGE_SIZE] != (i & 0xFF)){
      printf("  ERROR: Heap page %d corrupted!\n", i);
      errors++;
    }
  }
  
  // Check second allocation
  printf("  Checking second heap allocation...\n");
  for(int i = 0; i < more_pages; i++){
    if(i % 50 == 0){
      printf("  Verifying page %d/%d...\n", i, more_pages);
    }
    if(more[i * PAGE_SIZE] != ((i + 100) & 0xFF)){
      printf("  ERROR: Page %d corrupted!\n", i);
      errors++;
    }
  }
  
  if(errors == 0){
    printf("\n SUCCESS: All pages verified correctly!\n");
  } else {
    printf("\n FAIL: %d pages corrupted\n", errors);
  }
  
  printf("\n=== TEST SUMMARY ===\n");
  printf("Expected behavior:\n");
  printf("  1. Pages evicted with 'EVICT va=X dirty' + SWAPOUT\n");
  printf("  2. On re-access: SWAPIN for swapped pages\n");
  printf("  3. All data should remain intact after swapping\n\n");
  
  // Phase 4: Test memstat syscall
  printf("Phase 4: Testing memstat syscall...\n");
  
  // Allocate info struct on heap to avoid stack overflow
  printf("  Allocating %d bytes for memstat...\n", (int)sizeof(struct proc_mem_stat));
  struct proc_mem_stat *info = (struct proc_mem_stat*)sbrk(sizeof(struct proc_mem_stat));
  if(info == (struct proc_mem_stat*)-1) {
    printf("  ERROR: failed to allocate memory for memstat\n");
    exit(1);
  }
  printf("  Allocated at address: %p\n", info);
  
  if(memstat(info) < 0) {
    printf("  ERROR: memstat failed\n");
    exit(1);
  }
  
  printf("  PID: %d\n", info->pid);
  printf("  Total pages tracked: %d\n", info->num_pages_total);
  printf("  Resident pages: %d\n", info->num_resident_pages);
  printf("  Swapped pages: %d\n", info->num_swapped_pages);
  printf("  Next FIFO seq: %d\n", info->next_fifo_seq);
  
  // Show first 10 pages
  int show = info->num_pages_total < 10 ? info->num_pages_total : 10;
  printf("\n  First %d pages:\n", show);
  printf("  VA               State      Dirty  Seq    Swap\n");
  printf("  ---------------- ---------- ------ ------ ----\n");
  
  for(int i = 0; i < show; i++) {
    char *state_str;
    if(info->pages[i].state == UNMAPPED) state_str = "UNMAPPED";
    else if(info->pages[i].state == RESIDENT) state_str = "RESIDENT";
    else if(info->pages[i].state == SWAPPED) state_str = "SWAPPED ";
    else state_str = "UNKNOWN ";
    
    printf("  0x%016lx %-10s %-6d %-6ld %d\n",
           info->pages[i].va,
           state_str,
           info->pages[i].is_dirty,
           info->pages[i].seq,
           info->pages[i].swap_slot);
  }
  
  printf("\n✓ memstat test completed!\n\n");
  
  exit(0);
}