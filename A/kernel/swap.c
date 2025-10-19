#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include "fs.h"
#include "sleeplock.h"
#include "file.h"
#include "stat.h"
#include "fcntl.h"

// Helper to format swap file name
static void
format_swap_name(char *buf, int pid)
{
  char *digits = "0123456789";
  int i, temp;
  
  buf[0] = '/';
  buf[1] = 'p';
  buf[2] = 'g';
  buf[3] = 's';
  buf[4] = 'w';
  buf[5] = 'p';
  
  // Format 5-digit PID
  temp = pid;
  for(i = 10; i >= 6; i--) {
    buf[i] = digits[temp % 10];
    temp /= 10;
  }
  buf[11] = '\0';
}

// Create a file (similar to static create in sysfile.c)
static struct inode*
create_file(char *path)
{
  struct inode *ip, *dp;
  char name[DIRSIZ];
  
  if((dp = nameiparent(path, name)) == 0)
    return 0;
  
  ilock(dp);
  
  if((ip = dirlookup(dp, name, 0)) != 0){
    iunlockput(dp);
    ilock(ip);
    return ip;  // File already exists
  }
  
  if((ip = ialloc(dp->dev, T_FILE)) == 0){
    iunlockput(dp);
    return 0;
  }
  
  ilock(ip);
  ip->nlink = 1;
  iupdate(ip);
  
  if(dirlink(dp, name, ip->inum) < 0){
    ip->nlink = 0;
    iupdate(ip);
    iunlockput(ip);
    iunlockput(dp);
    return 0;
  }
  
  iunlockput(dp);
  return ip;
}

// Initialize swap file for a process
// Called during exec()
int
swap_init(struct proc *p)
{
  char path[16];
  struct inode *ip;
  
  // Create swap file name: /pgswp%05d
  format_swap_name(path, p->pid);
  
  begin_op();
  
  // Create the swap file
  ip = create_file(path);
  if(ip == 0) {
    end_op();
    return -1;
  }
  
  // Open file for reading and writing
  p->swap_file = filealloc();
  if(p->swap_file == 0) {
    iunlockput(ip);
    end_op();
    return -1;
  }
  
  p->swap_file->type = FD_INODE;
  p->swap_file->ip = ip;
  p->swap_file->off = 0;
  p->swap_file->readable = 1;
  p->swap_file->writable = 1;
  
  iunlock(ip);
  end_op();
  
  // Initialize bitmap (all slots free)
  memset(p->swap_bitmap, 0, sizeof(p->swap_bitmap));
  p->swap_used_slots = 0;
  
  return 0;
}

// Free swap file for a process
// Called during exit()
void
swap_free(struct proc *p)
{
  char path[16];
  char name[DIRSIZ];
  struct inode *ip, *dp;
  struct dirent de;
  uint off;
  int reclaimed_slots = 0;
  
  if(p->swap_file == 0)
    return;
  
  // Log cleanup with number of slots being reclaimed
  reclaimed_slots = p->swap_used_slots;
  if(reclaimed_slots > 0) {
    printf("[pid %d] SWAPCLEANUP reclaimed=%d slots\n", p->pid, reclaimed_slots);
  }
  
  // Close the file
  fileclose(p->swap_file);
  p->swap_file = 0;
  
  // Delete the swap file using kernel unlink logic
  format_swap_name(path, p->pid);
  
  begin_op();
  
  // Get parent directory and file name
  if((dp = nameiparent(path, name)) == 0){
    end_op();
    goto cleanup;
  }
  
  ilock(dp);
  
  // Look up the file
  if((ip = dirlookup(dp, name, &off)) == 0){
    iunlockput(dp);
    end_op();
    goto cleanup;
  }
  
  ilock(ip);
  
  // Remove directory entry
  memset(&de, 0, sizeof(de));
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    panic("swap_free: writei");
  
  iunlockput(dp);
  
  // Decrement link count
  ip->nlink--;
  iupdate(ip);
  iunlockput(ip);
  
  end_op();
  
cleanup:
  // Clear bitmap
  memset(p->swap_bitmap, 0, sizeof(p->swap_bitmap));
  p->swap_used_slots = 0;
}

// Allocate a swap slot
// Returns slot number (0-1023) or -1 if full
// Max capacity: 1024 slots × 4KB = 4MB per process
int
swap_alloc_slot(struct proc *p)
{
  int i, j;
  
  // Scan bitmap for first zero bit (16 words × 64 bits = 1024 slots)
  for(i = 0; i < 16; i++) {
    if(p->swap_bitmap[i] != 0xFFFFFFFFFFFFFFFF) {
      // Found a word with free bits
      for(j = 0; j < 64; j++) {
        if((p->swap_bitmap[i] & (1UL << j)) == 0) {
          // Found free slot
          p->swap_bitmap[i] |= (1UL << j);
          p->swap_used_slots++;
          return i * 64 + j;
        }
      }
    }
  }
  
  // No free slots - swap file is full (4MB limit reached)
  return -1;
}

// Free a swap slot
void
swap_free_slot(struct proc *p, int slot)
{
  if(slot < 0 || slot >= 1024)
    return;
  
  int word = slot / 64;
  int bit = slot % 64;
  
  // Clear the bit
  p->swap_bitmap[word] &= ~(1UL << bit);
  p->swap_used_slots--;
}

// Write a page to swap
// Returns 0 on success, -1 on failure
int
swap_out(struct proc *p, int slot, uint64 pa)
{
  if(p->swap_file == 0)
    return -1;
  
  // Calculate offset in swap file
  uint64 offset = slot * PGSIZE;
  
  // Write page to swap file
  begin_op();
  ilock(p->swap_file->ip);
  
  int n = writei(p->swap_file->ip, 0, pa, offset, PGSIZE);
  
  iunlock(p->swap_file->ip);
  end_op();
  
  if(n != PGSIZE)
    return -1;
  
  return 0;
}

// Read a page from swap
// Returns 0 on success, -1 on failure
int
swap_in(struct proc *p, int slot, uint64 pa)
{
  if(p->swap_file == 0)
    return -1;
  
  // Calculate offset in swap file
  uint64 offset = slot * PGSIZE;
  
  // Read page from swap file
  begin_op();
  ilock(p->swap_file->ip);
  
  int n = readi(p->swap_file->ip, 0, pa, offset, PGSIZE);
  
  iunlock(p->swap_file->ip);
  end_op();
  
  if(n != PGSIZE)
    return -1;
  
  return 0;
}

// ============ Page Metadata Management ============

// Find page info by VA
struct page_info*
page_find(struct proc *p, uint64 va)
{
  va = PGROUNDDOWN(va);
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].va == va)
      return &p->pages[i];
  }
  return 0;
}

// Add or update page info
struct page_info*
page_add(struct proc *p, uint64 va, int in_segment)
{
  va = PGROUNDDOWN(va);
  
  // Check if already exists
  struct page_info *pi = page_find(p, va);
  if(pi)
    return pi;
  
  // Add new entry
  if(p->num_pages >= 512)
    return 0;  // Page table full
  
  pi = &p->pages[p->num_pages++];
  pi->va = va;
  pi->state = 1;  // resident
  pi->swap_slot = -1;
  pi->dirty = 0;
  pi->fifo_seq = p->fifo_seq_counter++;
  pi->in_segment = in_segment;
  
  return pi;
}

// Remove page info
void
page_remove(struct proc *p, uint64 va)
{
  va = PGROUNDDOWN(va);
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].va == va) {
      // Shift remaining entries
      for(int j = i; j < p->num_pages - 1; j++) {
        p->pages[j] = p->pages[j + 1];
      }
      p->num_pages--;
      return;
    }
  }
}

// ============ FIFO Queue Management ============

// Add page to FIFO tail
void
fifo_add(struct proc *p, uint64 va)
{
  if(p->fifo_size >= 512)
    return;  // Queue full
  
  p->fifo_queue[p->fifo_tail] = va;
  p->fifo_tail = (p->fifo_tail + 1) % 512;
  p->fifo_size++;
}

// Remove and return page from FIFO head
uint64
fifo_remove_head(struct proc *p)
{
  if(p->fifo_size == 0)
    return 0;
  
  uint64 va = p->fifo_queue[p->fifo_head];
  p->fifo_head = (p->fifo_head + 1) % 512;
  p->fifo_size--;
  
  return va;
}

// Remove specific VA from FIFO (when swapped in)
void
fifo_remove_va(struct proc *p, uint64 va)
{
  va = PGROUNDDOWN(va);
  
  // Find the VA in queue
  int found = -1;
  for(int i = 0; i < p->fifo_size; i++) {
    int idx = (p->fifo_head + i) % 512;
    if(p->fifo_queue[idx] == va) {
      found = idx;
      break;
    }
  }
  
  if(found < 0)
    return;
  
  // Shift remaining entries
  for(int i = 0; i < p->fifo_size - 1; i++) {
    int curr = (found + i) % 512;
    int next = (found + i + 1) % 512;
    p->fifo_queue[curr] = p->fifo_queue[next];
  }
  
  p->fifo_tail = (p->fifo_tail - 1 + 512) % 512;
  p->fifo_size--;
}

// ============ Page Eviction ============

// Evict a page from the process's resident set
// Returns 0 on success, -1 on failure
int
evict_page(struct proc *p)
{
  if(p->fifo_size == 0)
    return -1;  // No pages to evict
  
  // Peek at victim (don't remove yet)
  uint64 victim_va = p->fifo_queue[p->fifo_head];
  
  // Find page metadata
  struct page_info *pi = page_find(p, victim_va);
  if(pi == 0) {
    // Page not tracked - remove from FIFO and try next
    fifo_remove_head(p);
    printf("[pid %d] evict_page: page info not found for va=0x%lx, skipping\n", p->pid, victim_va);
    return evict_page(p);  // Try next page
  }
  
  // Get physical address before unmapping
  uint64 pa = walkaddr(p->pagetable, victim_va);
  if(pa == 0) {
    // Page not mapped - remove from FIFO and try next
    fifo_remove_head(p);
    printf("[pid %d] evict_page: page not mapped va=0x%lx, skipping\n", p->pid, victim_va);
    return evict_page(p);  // Try next page
  }
  
  // Now remove from FIFO (we've confirmed it's valid)
  fifo_remove_head(p);
  
  // Log VICTIM with FIFO sequence
  printf("[pid %d] VICTIM va=0x%lx fifo_seq=%d\n", p->pid, victim_va, (int)pi->fifo_seq);
  
  // Determine if page is clean or dirty
  int is_clean = 0;
  
  // Page is clean if:
  // 1. It's in a text/data segment (in_segment >= 0)
  // 2. AND it hasn't been modified (dirty == 0)
  if(pi->in_segment >= 0 && pi->dirty == 0) {
    is_clean = 1;
  }
  
  if(is_clean) {
    // Clean page - just discard (backed by executable)
    printf("[pid %d] EVICT va=0x%lx clean\n", p->pid, victim_va);
    
    // Update metadata
    pi->state = 0;  // unmapped
    pi->swap_slot = -1;
  } else {
    // Dirty page - must write to swap
    int slot = swap_alloc_slot(p);
    if(slot < 0) {
      // No swap space available (1024 slots = 4MB limit)
      printf("[pid %d] SWAPFULL used=%d/1024\n", p->pid, p->swap_used_slots);
      p->swap_full = 1;  // Set flag for trap handler
      return -1;
    }
    
    printf("[pid %d] EVICT va=0x%lx dirty\n", p->pid, victim_va);
    
    // Write page to swap
    if(swap_out(p, slot, pa) < 0) {
      swap_free_slot(p, slot);
      printf("[pid %d] evict_page: swap_out failed\n", p->pid);
      return -1;
    }
    
    printf("[pid %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, victim_va, slot);
    
    // Update metadata
    pi->state = 2;  // swapped
    pi->swap_slot = slot;
  }
  
  // Unmap the page (clear PTE_V bit)
  uvmunmap(p->pagetable, victim_va, 1, 1);
  
  return 0;
}

// Allocate physical page with eviction on failure
// Returns physical address or 0 on failure
uint64
kalloc_with_evict(struct proc *p)
{
  uint64 mem = (uint64)kalloc();
  
  if(mem == 0) {
    // Out of memory - try eviction
    printf("[pid %d] MEMFULL\n", p->pid);
    
    if(evict_page(p) < 0) {
      // Eviction failed
      return 0;
    }
    
    // Retry allocation
    mem = (uint64)kalloc();
    if(mem == 0) {
      printf("[pid %d] KILL out-of-memory\n", p->pid);
      return 0;
    }
  }
  
  return mem;
}
