**User:**

<task>
Can you go  through my xv6 code base once and let me know about the memory layout. Is the user stack on top of the user heap or is it the opposit. PLease go through my kernel files
</task>
<environment_details>
# VSCode Visible Files
kernel/vm.c,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/0,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/1,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/2,../../../../../request_0f70d1c0-331f-4183-8027-cb79614b30e5/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/1,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/2

# VSCode Open Tabs
user/ulib.c,user/swaptest.c,user/memstat_test.c,kernel/sysproc.c,kernel/proc.h,kernel/proc.c,kernel/exec.c,kernel/fs.h,kernel/memstat.h,kernel/syscall.h,kernel/syscall.c,user/usys.pl,user/user.h,Makefile,kernel/memlayout.h,kernel/param.h,kernel/file.h,kernel/sleeplock.h,kernel/log.c,kernel/riscv.h

# Current Time
Current time in ISO 8601 UTC format: 2025-10-18T13:13:21.685Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>ask</slug>
<name>❓ Ask</name>
<model>copilot/gpt-5-mini</model>


# Current Workspace Directory (/home/Mukund/academics/OSN/xv6-riscv) Files
.dir-locals.el
.editorconfig
.gdbinit.tmpl-riscv
.gitignore
LICENSE
Makefile
README
test-xv6.py
kernel/
kernel/bio.c
kernel/buf.h
kernel/console.c
kernel/defs.h
kernel/elf.h
kernel/entry.S
kernel/exec.c
kernel/fcntl.h
kernel/file.c
kernel/file.h
kernel/fs.c
kernel/fs.h
kernel/kalloc.c
kernel/kernel.ld
kernel/kernelvec.S
kernel/log.c
kernel/main.c
kernel/memlayout.h
kernel/memstat.h
kernel/param.h
kernel/pipe.c
kernel/plic.c
kernel/printf.c
kernel/proc.c
kernel/proc.h
kernel/riscv.h
kernel/sleeplock.c
kernel/sleeplock.h
kernel/spinlock.c
kernel/spinlock.h
kernel/start.c
kernel/stat.h
kernel/string.c
kernel/swtch.S
kernel/syscall.c
kernel/syscall.h
kernel/sysfile.c
kernel/sysproc.c
kernel/trampoline.S
kernel/trap.c
kernel/types.h
kernel/uart.c
kernel/virtio_disk.c
kernel/virtio.h
kernel/vm.c
kernel/vm.h
user/
user/cat.c
user/dorphan.c
user/echo.c
user/forktest.c
user/forphan.c
user/grep.c
user/grind.c
user/init.c
user/kill.c
user/ln.c
user/logstress.c
user/ls.c
user/memstat_test.c
user/mkdir.c
user/printf.c
user/rm.c
user/sh.c
user/stressfs.c
user/swaptest.c
user/ulib.c
user/umalloc.c
user/user.h
user/user.ld
user/usertests.c
user/usys.pl
user/wc.c
user/zombie.c
You have not created a todo list yet. Create one with `update_todo_list` if your task is complicated or involves multiple steps.
</environment_details>

---

**Assistant:**

<read_file>
<args>
  <file>
    <path>kernel/memlayout.h</path>
  </file>
  <file>
    <path>kernel/vm.c</path>
  </file>
  <file>
    <path>kernel/vm.h</path>
  </file>
  <file>
    <path>kernel/exec.c</path>
  </file>
  <file>
    <path>kernel/proc.c</path>
  </file>
</args>
</read_file>

---

**User:**

[read_file for 5 files] Result:
<files>
<file><path>kernel/memlayout.h</path>
<content lines="1-59">
 1 | // Physical memory layout
 2 | 
 3 | // qemu -machine virt is set up like this,
 4 | // based on qemu's hw/riscv/virt.c:
 5 | //
 6 | // 00001000 -- boot ROM, provided by qemu
 7 | // 02000000 -- CLINT
 8 | // 0C000000 -- PLIC
 9 | // 10000000 -- uart0 
10 | // 10001000 -- virtio disk 
11 | // 80000000 -- qemu's boot ROM loads the kernel here,
12 | //             then jumps here.
13 | // unused RAM after 80000000.
14 | 
15 | // the kernel uses physical memory thus:
16 | // 80000000 -- entry.S, then kernel text and data
17 | // end -- start of kernel page allocation area
18 | // PHYSTOP -- end RAM used by the kernel
19 | 
20 | // qemu puts UART registers here in physical memory.
21 | #define UART0 0x10000000L
22 | #define UART0_IRQ 10
23 | 
24 | // virtio mmio interface
25 | #define VIRTIO0 0x10001000
26 | #define VIRTIO0_IRQ 1
27 | 
28 | // qemu puts platform-level interrupt controller (PLIC) here.
29 | #define PLIC 0x0c000000L
30 | #define PLIC_PRIORITY (PLIC + 0x0)
31 | #define PLIC_PENDING (PLIC + 0x1000)
32 | #define PLIC_SENABLE(hart) (PLIC + 0x2080 + (hart)*0x100)
33 | #define PLIC_SPRIORITY(hart) (PLIC + 0x201000 + (hart)*0x2000)
34 | #define PLIC_SCLAIM(hart) (PLIC + 0x201004 + (hart)*0x2000)
35 | 
36 | // the kernel expects there to be RAM
37 | // for use by the kernel and user pages
38 | // from physical address 0x80000000 to PHYSTOP.
39 | #define KERNBASE 0x80000000L
40 | #define PHYSTOP (KERNBASE + 128*1024*1024)
41 | 
42 | // map the trampoline page to the highest address,
43 | // in both user and kernel space.
44 | #define TRAMPOLINE (MAXVA - PGSIZE)
45 | 
46 | // map kernel stacks beneath the trampoline,
47 | // each surrounded by invalid guard pages.
48 | #define KSTACK(p) (TRAMPOLINE - ((p)+1)* 2*PGSIZE)
49 | 
50 | // User memory layout.
51 | // Address zero first:
52 | //   text
53 | //   original data and bss
54 | //   fixed-size stack
55 | //   expandable heap
56 | //   ...
57 | //   TRAPFRAME (p->trapframe, used by the trampoline)
58 | //   TRAMPOLINE (the same page as in the kernel)
59 | #define TRAPFRAME (TRAMPOLINE - PGSIZE)
</content>
</file>
<file><path>kernel/vm.c</path>
<content lines="1-1038">
   1 | #include "param.h"
   2 | #include "types.h"
   3 | #include "memlayout.h"
   4 | #include "elf.h"
   5 | #include "riscv.h"
   6 | #include "defs.h"
   7 | #include "spinlock.h"
   8 | #include "proc.h"
   9 | #include "fs.h"
  10 | 
  11 | uint64
  12 | fifo_enqueue(struct proc *p, uint64 va);
  13 | 
  14 | 
  15 | /*
  16 |  * the kernel's page table.
  17 |  */
  18 | pagetable_t kernel_pagetable;
  19 | 
  20 | extern char etext[];  // kernel.ld sets this to end of kernel code.
  21 | 
  22 | extern char trampoline[]; // trampoline.S
  23 | 
  24 | // Make a direct-map page table for the kernel.
  25 | pagetable_t
  26 | kvmmake(void)
  27 | {
  28 |   pagetable_t kpgtbl;
  29 | 
  30 |   kpgtbl = (pagetable_t) kalloc();
  31 |   memset(kpgtbl, 0, PGSIZE);
  32 | 
  33 |   // uart registers
  34 |   kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
  35 | 
  36 |   // virtio mmio disk interface
  37 |   kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
  38 | 
  39 |   // PLIC
  40 |   kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
  41 | 
  42 |   // map kernel text executable and read-only.
  43 |   kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
  44 | 
  45 |   // map kernel data and the physical RAM we'll make use of.
  46 |   kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
  47 | 
  48 |   // map the trampoline for trap entry/exit to
  49 |   // the highest virtual address in the kernel.
  50 |   kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
  51 | 
  52 |   // allocate and map a kernel stack for each process.
  53 |   proc_mapstacks(kpgtbl);
  54 |   
  55 |   return kpgtbl;
  56 | }
  57 | 
  58 | // add a mapping to the kernel page table.
  59 | // only used when booting.
  60 | // does not flush TLB or enable paging.
  61 | void
  62 | kvmmap(pagetable_t kpgtbl, uint64 va, uint64 pa, uint64 sz, int perm)
  63 | {
  64 |   if(mappages(kpgtbl, va, sz, pa, perm) != 0)
  65 |     panic("kvmmap");
  66 | }
  67 | 
  68 | // Initialize the kernel_pagetable, shared by all CPUs.
  69 | void
  70 | kvminit(void)
  71 | {
  72 |   kernel_pagetable = kvmmake();
  73 | }
  74 | 
  75 | // Switch the current CPU's h/w page table register to
  76 | // the kernel's page table, and enable paging.
  77 | void
  78 | kvminithart()
  79 | {
  80 |   // wait for any previous writes to the page table memory to finish.
  81 |   sfence_vma();
  82 | 
  83 |   w_satp(MAKE_SATP(kernel_pagetable));
  84 | 
  85 |   // flush stale entries from the TLB.
  86 |   sfence_vma();
  87 | }
  88 | 
  89 | // Return the address of the PTE in page table pagetable
  90 | // that corresponds to virtual address va.  If alloc!=0,
  91 | // create any required page-table pages.
  92 | //
  93 | // The risc-v Sv39 scheme has three levels of page-table
  94 | // pages. A page-table page contains 512 64-bit PTEs.
  95 | // A 64-bit virtual address is split into five fields:
  96 | //   39..63 -- must be zero.
  97 | //   30..38 -- 9 bits of level-2 index.
  98 | //   21..29 -- 9 bits of level-1 index.
  99 | //   12..20 -- 9 bits of level-0 index.
 100 | //    0..11 -- 12 bits of byte offset within the page.
 101 | pte_t *
 102 | walk(pagetable_t pagetable, uint64 va, int alloc)
 103 | {
 104 |   if(va >= MAXVA)
 105 |     panic("walk");
 106 | 
 107 |   for(int level = 2; level > 0; level--) {
 108 |     pte_t *pte = &pagetable[PX(level, va)];
 109 |     if(*pte & PTE_V) {
 110 |       pagetable = (pagetable_t)PTE2PA(*pte);
 111 |     } else {
 112 |       if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
 113 |         return 0;
 114 |       memset(pagetable, 0, PGSIZE);
 115 |       *pte = PA2PTE(pagetable) | PTE_V;
 116 |     }
 117 |   }
 118 |   return &pagetable[PX(0, va)];
 119 | }
 120 | 
 121 | // Look up a virtual address, return the physical address,
 122 | // or 0 if not mapped.
 123 | // Can only be used to look up user pages.
 124 | uint64
 125 | walkaddr(pagetable_t pagetable, uint64 va)
 126 | {
 127 |   pte_t *pte;
 128 |   uint64 pa;
 129 | 
 130 |   if(va >= MAXVA)
 131 |     return 0;
 132 | 
 133 |   pte = walk(pagetable, va, 0);
 134 |   if(pte == 0)
 135 |     return 0;
 136 |   if((*pte & PTE_V) == 0)
 137 |     return 0;
 138 |   if((*pte & PTE_U) == 0)
 139 |     return 0;
 140 |   pa = PTE2PA(*pte);
 141 |   return pa;
 142 | }
 143 | 
 144 | // Create PTEs for virtual addresses starting at va that refer to
 145 | // physical addresses starting at pa.
 146 | // va and size MUST be page-aligned.
 147 | // Returns 0 on success, -1 if walk() couldn't
 148 | // allocate a needed page-table page.
 149 | int
 150 | mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
 151 | {
 152 |   uint64 a, last;
 153 |   pte_t *pte;
 154 | 
 155 |   if((va % PGSIZE) != 0)
 156 |     panic("mappages: va not aligned");
 157 | 
 158 |   if((size % PGSIZE) != 0)
 159 |     panic("mappages: size not aligned");
 160 | 
 161 |   if(size == 0)
 162 |     panic("mappages: size");
 163 |   
 164 |   a = va;
 165 |   last = va + size - PGSIZE;
 166 |   for(;;){
 167 |     if((pte = walk(pagetable, a, 1)) == 0)
 168 |       return -1;
 169 |     // Only panic if trying to remap a valid (resident) page
 170 |     // Allow mapping over a swapped PTE (PTE_S set, PTE_V clear)
 171 |     if(*pte & PTE_V) {
 172 |       // PTE is valid - this is a real remap, panic
 173 |       panic("mappages: remap");
 174 |     }
 175 |     // If PTE was swapped (!PTE_V but has other bits), we can overwrite it
 176 |     *pte = PA2PTE(pa) | perm | PTE_V;
 177 |     if(a == last)
 178 |       break;
 179 |     a += PGSIZE;
 180 |     pa += PGSIZE;
 181 |   }
 182 |   return 0;
 183 | }
 184 | 
 185 | // create an empty user page table.
 186 | // returns 0 if out of memory.
 187 | pagetable_t
 188 | uvmcreate()
 189 | {
 190 |   pagetable_t pagetable;
 191 |   pagetable = (pagetable_t) kalloc();
 192 |   if(pagetable == 0)
 193 |     return 0;
 194 |   memset(pagetable, 0, PGSIZE);
 195 |   return pagetable;
 196 | }
 197 | 
 198 | // Remove npages of mappings starting from va. va must be
 199 | // page-aligned. It's OK if the mappings don't exist.
 200 | // Optionally free the physical memory.
 201 | void
 202 | uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
 203 | {
 204 |   uint64 a;
 205 |   pte_t *pte;
 206 | 
 207 |   if((va % PGSIZE) != 0)
 208 |     panic("uvmunmap: not aligned");
 209 | 
 210 |   for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
 211 |     if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
 212 |       continue;   
 213 |     if((*pte & PTE_V) == 0)  // has physical page been allocated?
 214 |       continue;
 215 |     if(do_free){
 216 |       uint64 pa = PTE2PA(*pte);
 217 |       kfree((void*)pa);
 218 |     }
 219 |     *pte = 0;
 220 |   }
 221 | }
 222 | 
 223 | // Allocate PTEs and physical memory to grow a process from oldsz to
 224 | // newsz, which need not be page aligned.  Returns new size or 0 on error.
 225 | uint64
 226 | uvmalloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
 227 | {
 228 |   char *mem;
 229 |   uint64 a;
 230 |   struct proc *p = myproc();
 231 | 
 232 |   if(newsz < oldsz)
 233 |     return oldsz;
 234 | 
 235 |   oldsz = PGROUNDUP(oldsz);
 236 |   for(a = oldsz; a < newsz; a += PGSIZE){
 237 |     mem = kalloc();
 238 |     if(mem == 0){
 239 |       uvmdealloc(pagetable, a, oldsz);
 240 |       return 0;
 241 |     }
 242 |     memset(mem, 0, PGSIZE);
 243 |     if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
 244 |       kfree(mem);
 245 |       uvmdealloc(pagetable, a, oldsz);
 246 |       return 0;
 247 |     }
 248 |     // Add the page to FIFO queue and log it as resident
 249 |     if (p) {
 250 |       fifo_enqueue(p, a);
 251 |     }
 252 |   }
 253 |   return newsz;
 254 | }
 255 | 
 256 | // Deallocate user pages to bring the process size from oldsz to
 257 | // newsz.  oldsz and newsz need not be page-aligned, nor does newsz
 258 | // need to be less than oldsz.  oldsz can be larger than the actual
 259 | // process size.  Returns the new process size.
 260 | uint64
 261 | uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
 262 | {
 263 |   if(newsz >= oldsz)
 264 |     return oldsz;
 265 | 
 266 |   if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
 267 |     int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
 268 |     uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
 269 |   }
 270 | 
 271 |   return newsz;
 272 | }
 273 | 
 274 | // Recursively free page-table pages.
 275 | // All leaf mappings must already have been removed.
 276 | void
 277 | freewalk(pagetable_t pagetable)
 278 | {
 279 |   // there are 2^9 = 512 PTEs in a page table.
 280 |   for(int i = 0; i < 512; i++){
 281 |     pte_t pte = pagetable[i];
 282 |     if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
 283 |       // this PTE points to a lower-level page table.
 284 |       uint64 child = PTE2PA(pte);
 285 |       freewalk((pagetable_t)child);
 286 |       pagetable[i] = 0;
 287 |     } else if(pte & PTE_V){
 288 |       panic("freewalk: leaf");
 289 |     }
 290 |   }
 291 |   kfree((void*)pagetable);
 292 | }
 293 | 
 294 | // Free user memory pages,
 295 | // then free page-table pages.
 296 | void
 297 | uvmfree(pagetable_t pagetable, uint64 sz)
 298 | {
 299 |   if(sz > 0)
 300 |     uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
 301 |   freewalk(pagetable);
 302 | }
 303 | 
 304 | // Given a parent process's page table, copy
 305 | // its memory into a child's page table.
 306 | // Copies both the page table and the
 307 | // physical memory.
 308 | // returns 0 on success, -1 on failure.
 309 | // frees any allocated pages on failure.
 310 | int
 311 | uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
 312 | {
 313 |   pte_t *pte;
 314 |   uint64 pa, i;
 315 |   uint flags;
 316 |   char *mem;
 317 | 
 318 |   for(i = 0; i < sz; i += PGSIZE){
 319 |     if((pte = walk(old, i, 0)) == 0)
 320 |       continue;   // page table entry hasn't been allocated
 321 |     if((*pte & PTE_V) == 0)
 322 |       continue;   // physical page hasn't been allocated
 323 |     pa = PTE2PA(*pte);
 324 |     flags = PTE_FLAGS(*pte);
 325 |     if((mem = kalloc()) == 0)
 326 |       goto err;
 327 |     memmove(mem, (char*)pa, PGSIZE);
 328 |     if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
 329 |       kfree(mem);
 330 |       goto err;
 331 |     }
 332 |   }
 333 |   return 0;
 334 | 
 335 |  err:
 336 |   uvmunmap(new, 0, i / PGSIZE, 1);
 337 |   return -1;
 338 | }
 339 | 
 340 | // mark a PTE invalid for user access.
 341 | // used by exec for the user stack guard page.
 342 | void
 343 | uvmclear(pagetable_t pagetable, uint64 va)
 344 | {
 345 |   pte_t *pte;
 346 |   
 347 |   pte = walk(pagetable, va, 0);
 348 |   if(pte == 0)
 349 |     panic("uvmclear");
 350 |   *pte &= ~PTE_U;
 351 | }
 352 | 
 353 | // Copy from kernel to user.
 354 | // Copy len bytes from src to virtual address dstva in a given page table.
 355 | // Return 0 on success, -1 on error.
 356 | int
 357 | copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
 358 | {
 359 |   uint64 n, va0, pa0;
 360 |   pte_t *pte;
 361 | 
 362 |   while(len > 0){
 363 |     va0 = PGROUNDDOWN(dstva);
 364 |     if(va0 >= MAXVA)
 365 |       return -1;
 366 |     pa0 = walkaddr(pagetable, va0);
 367 |     if(pa0 == 0) {
 368 |       if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
 369 |         return -1;
 370 |       }
 371 |     }
 372 | 
 373 |     pte = walk(pagetable, va0, 0);
 374 |     // forbid copyout over read-only user text pages.
 375 |     if((*pte & PTE_W) == 0)
 376 |       return -1;
 377 |       
 378 |     n = PGSIZE - (dstva - va0);
 379 |     if(n > len)
 380 |       n = len;
 381 |     memmove((void *)(pa0 + (dstva - va0)), src, n);
 382 | 
 383 |     len -= n;
 384 |     src += n;
 385 |     dstva = va0 + PGSIZE;
 386 |   }
 387 |   return 0;
 388 | }
 389 | 
 390 | // Copy from user to kernel.
 391 | // Copy len bytes to dst from virtual address srcva in a given page table.
 392 | // Return 0 on success, -1 on error.
 393 | int
 394 | copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
 395 | {
 396 |   uint64 n, va0, pa0;
 397 | 
 398 |   while(len > 0){
 399 |     va0 = PGROUNDDOWN(srcva);
 400 |     if(va0 >= MAXVA)
 401 |       return -1;
 402 |     pa0 = walkaddr(pagetable, va0);
 403 |     if(pa0 == 0) {
 404 |       if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
 405 |         return -1;
 406 |       }
 407 |     }
 408 |     n = PGSIZE - (srcva - va0);
 409 |     if(n > len)
 410 |       n = len;
 411 |     memmove(dst, (void *)(pa0 + (srcva - va0)), n);
 412 | 
 413 |     len -= n;
 414 |     dst += n;
 415 |     srcva = va0 + PGSIZE;
 416 |   }
 417 |   return 0;
 418 | }
 419 | 
 420 | // Copy a null-terminated string from user to kernel.
 421 | // Copy bytes to dst from virtual address srcva in a given page table,
 422 | // until a '\0', or max.
 423 | // Return 0 on success, -1 on error.
 424 | int
 425 | copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
 426 | {
 427 |   uint64 n, va0, pa0;
 428 |   int got_null = 0;
 429 | 
 430 |   while(got_null == 0 && max > 0){
 431 |     va0 = PGROUNDDOWN(srcva);
 432 |     if(va0 >= MAXVA)
 433 |       return -1;
 434 |     pa0 = walkaddr(pagetable, va0);
 435 |     if(pa0 == 0)
 436 |       return -1;
 437 |     n = PGSIZE - (srcva - va0);
 438 |     if(n > max)
 439 |       n = max;
 440 | 
 441 |     char *p = (char *) (pa0 + (srcva - va0));
 442 |     while(n > 0){
 443 |       if(*p == '\0'){
 444 |         *dst = '\0';
 445 |         got_null = 1;
 446 |         break;
 447 |       } else {
 448 |         *dst = *p;
 449 |       }
 450 |       --n;
 451 |       --max;
 452 |       p++;
 453 |       dst++;
 454 |     }
 455 | 
 456 |     srcva = va0 + PGSIZE;
 457 |   }
 458 |   if(got_null){
 459 |     return 0;
 460 |   } else {
 461 |     return -1;
 462 |   }
 463 | }
 464 | 
 465 | //helper to read the swap slot 
 466 | int
 467 | read_swap_slot(struct proc *p, int slot, char *kpa)
 468 | {
 469 |   if (p == 0 || p->swapfile == 0)
 470 |     return -1;
 471 |   ilock(p->swapfile);
 472 |   int r = readi(p->swapfile, 0, (uint64)kpa, ((uint64)slot) * PGSIZE, PGSIZE);
 473 |   iunlock(p->swapfile);
 474 |   return (r == PGSIZE) ? 0 : -1;
 475 | }
 476 | 
 477 | 
 478 | 
 479 | // allocate and map user memory if process is referencing a page
 480 | // that was lazily allocated in sys_sbrk().
 481 | // returns 0 if va is invalid or already mapped, or if
 482 | // out of physical memory, and physical address if successful.
 483 | uint64
 484 | vmfault(pagetable_t pagetable, uint64 va, int read)
 485 | {
 486 |   // read: 0 = generic (copyin/copyout), 1 = load fault, 2 = instruction fault
 487 |   uint64 mem;
 488 |   struct proc *p = myproc();
 489 | 
 490 |   // Normalize address to page boundary first.
 491 |   va = PGROUNDDOWN(va);
 492 | 
 493 |   // Reject addresses >= MAXVA immediately
 494 |   if(va >= MAXVA)
 495 |     return 0;
 496 | 
 497 |   // Always log the pagefault event first (per auditing rules).
 498 |   const char *access = (read == 2) ? "exec" : ((read == 1) ? "read" : "write");
 499 |   const char *cause = "heap"; // default, refine below
 500 | 
 501 |   // If PTE exists and marks swapped, that's a swap cause.
 502 |   pte_t *maybe_pte = walk(pagetable, va, 0);
 503 |   if (maybe_pte && PTE_IS_SWAPPED(*maybe_pte)) {
 504 |     cause = "swap";
 505 |   } else {
 506 |     // Check if this is within the stack region (for cause determination only)
 507 |     // Use the recorded p->stack_top (set by exec) rather than p->sz which may be
 508 |     // modified by sbrk/grow and would wrongly move the guard page. Stack region is:
 509 |     //   guard page = [stack_top - (USERSTACK+1)*PGSIZE, stack_top - USERSTACK*PGSIZE)
 510 |     //   valid stack = [stack_top - USERSTACK*PGSIZE, stack_top)
 511 |     if (p->stack_top > 0 && p->stack_top > (USERSTACK+1)*PGSIZE) {
 512 |       uint64 stack_guard = p->stack_top - (USERSTACK+1)*PGSIZE;
 513 |       uint64 stack_top = p->stack_top;
 514 |       
 515 |       // Check if fault is on the guard page itself
 516 |       if (va >= stack_guard && va < (stack_guard + PGSIZE)) {
 517 |         // This is the guard page - reject access
 518 |         printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access);
 519 |         return 0;
 520 |       }
 521 |       
 522 |       // Valid stack pages are from (guard + PGSIZE) to stack_top
 523 |       if (va >= (stack_guard + PGSIZE) && va < stack_top) {
 524 |         cause = "stack";
 525 |       }
 526 |     }
 527 |     
 528 |     // Check executable segments for exec-causes
 529 |     if (read == 2 && p->exec) {
 530 |       struct proghdr ph;
 531 |       ilock(p->exec);
 532 |       for (int i = 0; i < p->elf_phnum; i++) {
 533 |         if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
 534 |             != sizeof(ph))
 535 |           break;
 536 |         if (ph.type != ELF_PROG_LOAD)
 537 |           continue;
 538 |         uint64 seg_start = ph.vaddr;
 539 |         uint64 seg_end = ph.vaddr + ph.memsz;
 540 |         if (va >= seg_start && va < seg_end) {
 541 |           cause = "exec";
 542 |           break;
 543 |         }
 544 |       }
 545 |       iunlock(p->exec);
 546 |     }
 547 |   }
 548 | 
 549 |   printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s p->sz=0x%lx\n", p->pid, va, access, cause, p->sz);
 550 | 
 551 |   // Check bounds: reject if outside heap or stack regions.
 552 |   // Allow accesses within the heap [0, p->sz) OR within the stack region recorded in p->stack_top.
 553 |   int in_stack = 0;
 554 |   if (p->stack_top > 0 && p->stack_top > (USERSTACK+1)*PGSIZE) {
 555 |     uint64 stack_guard = p->stack_top - (USERSTACK+1)*PGSIZE;
 556 |     uint64 stack_start = stack_guard + PGSIZE;
 557 |     uint64 stack_end = p->stack_top;
 558 |     if (va >= stack_start && va < stack_end) {
 559 |       in_stack = 1;
 560 |     }
 561 |   }
 562 |   if (va >= p->sz && !in_stack) {
 563 |     printf("[pid %d] KILL invalid-access va=0x%lx access=%s (va >= p->sz=0x%lx)\n", p->pid, va, access, p->sz);
 564 |     return 0;
 565 |   }
 566 | 
 567 |   // Helper forward declarations (local static functions are below).
 568 |   extern int swap_slot_alloc(struct proc *p);
 569 |   extern void swap_slot_free(struct proc *p, int slot);
 570 | 
 571 |   // If there's an existing PTE, inspect it.
 572 |   pte_t *pte = walk(pagetable, va, 0);
 573 |   if (pte && (*pte & PTE_V) && (*pte & PTE_U)) {
 574 |     uint64 pa = PTE2PA(*pte);
 575 | 
 576 |     // If this is an instruction fetch fault but the page lacks X,
 577 |     // and the page belongs to an ELF loadable segment, try to populate
 578 |     // the page from the executable and set execute permission.
 579 |     if (read == 2 && ((*pte & PTE_X) == 0)) {
 580 |       if (p->exec) {
 581 |         struct proghdr ph;
 582 |         ilock(p->exec);
 583 |         for (int i = 0; i < p->elf_phnum; i++) {
 584 |           if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
 585 |               != sizeof(ph)) {
 586 |             // couldn't read program header; stop scanning
 587 |             iunlock(p->exec);
 588 |             break;
 589 |           }
 590 |           if (ph.type != ELF_PROG_LOAD)
 591 |             continue;
 592 |           uint64 seg_start = ph.vaddr;
 593 |           uint64 seg_end = ph.vaddr + ph.memsz;
 594 |           if (va >= seg_start && va < seg_end) {
 595 |             // This page belongs to the segment. Read file-backed bytes into the
 596 |             // existing physical page, then update the PTE flags to include X.
 597 |             char *kpa = (char*)pa;
 598 |             // zero before reading just in case
 599 |             memset(kpa, 0, PGSIZE);
 600 | 
 601 |             uint64 page_offset_in_seg = va - ph.vaddr;
 602 |             uint64 file_bytes_remaining = 0;
 603 |             if (ph.filesz > page_offset_in_seg)
 604 |               file_bytes_remaining = ph.filesz - page_offset_in_seg;
 605 |             uint64 n = file_bytes_remaining < PGSIZE ? file_bytes_remaining : PGSIZE;
 606 |             if (n > 0) {
 607 |               uint64 file_off = ph.off + page_offset_in_seg;
 608 |               if (readi(p->exec, 0, (uint64)kpa, file_off, n) != n) {
 609 |                 iunlock(p->exec);
 610 |                 return 0;
 611 |               }
 612 |             }
 613 | 
 614 |             int perm = PTE_U | PTE_R;
 615 |             if (ph.flags & ELF_PROG_FLAG_EXEC) perm |= PTE_X;
 616 |             if (ph.flags & ELF_PROG_FLAG_WRITE) perm |= PTE_W;
 617 | 
 618 |             // Update PTE atomically to include execute (and other) permissions.
 619 |             *pte = PA2PTE(pa) | perm | PTE_V;
 620 |             iunlock(p->exec);
 621 |             // Ensure TLB coherence then record this resident page in FIFO.
 622 |             sfence_vma();
 623 |             // Log LOADEXEC before making resident
 624 |             printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
 625 |             fifo_enqueue(p, va);
 626 |             return pa;
 627 |           }
 628 |         }
 629 |         iunlock(p->exec);
 630 |       }
 631 |       // Not part of executable segment or couldn't make executable.
 632 |       return 0;
 633 |     }
 634 | 
 635 |     // Already mapped and suitable for access.
 636 |     return PTE2PA(*pte);
 637 |   }
 638 | 
 639 |   // If PTE exists and marks swapped, bring it back from the swapfile.
 640 |   if (pte && PTE_IS_SWAPPED(*pte)) {
 641 |     int slot = (int)PTE2SWAP_SLOT(*pte);
 642 | 
 643 |     // Allocate physical memory (evict if necessary).
 644 |     mem = (uint64)kalloc();
 645 |     if (mem == 0) {
 646 |       // Memory full: log and try eviction
 647 |       printf("[pid %d] MEMFULL\n", p->pid);
 648 |       // The eviction code may perform disk I/O and sleep; enable interrupts
 649 |       // so that device interrupts and wakeups can proceed while we block.
 650 |       intr_on();
 651 |       extern uint64 evict_one_page(struct proc *p);
 652 |       mem = evict_one_page(p);
 653 |       intr_off();
 654 | 
 655 |       if (mem == 0)
 656 |         return 0;
 657 |     }
 658 | 
 659 |     // The following read from the swapfile may sleep while waiting for disk I/O.
 660 |     // Enable interrupts around it to allow the disk interrupt handler to run.
 661 |     intr_on();
 662 |     int read_ok = read_swap_slot(p, slot, (char*)mem);
 663 |     intr_off();
 664 |     if (read_ok != 0) {
 665 |       // read failed -> release frame and fail the fault.
 666 |       kfree((void*)mem);
 667 |       return 0;
 668 |     }
 669 | 
 670 |     // Capture permission bits stored in the swapped PTE.
 671 |     int perm = PTE_FLAGS(*pte) & (PTE_U | PTE_R | PTE_W | PTE_X);
 672 | 
 673 |     // Atomically install PTE while guarding against races on pte changes.
 674 |     acquire(&p->lock);
 675 |     // Re-check that the PTE still refers to the same swap slot.
 676 |     if (!PTE_IS_SWAPPED(*pte) || (int)PTE2SWAP_SLOT(*pte) != slot) {
 677 |       // Mapping changed concurrently; do not install. Release and fail so caller may retry.
 678 |       release(&p->lock);
 679 |       kfree((void*)mem);
 680 |       return 0;
 681 |     }
 682 |     // Install the PTE as a valid mapping to the physical page and clear A/D bits.
 683 |     *pte = PA2PTE(mem) | perm | PTE_V;
 684 |     *pte &= ~((pte_t)PTE_A | (pte_t)PTE_D);
 685 |     release(&p->lock);
 686 | 
 687 |     // Free the swap slot now that the page is resident.
 688 |     swap_slot_free(p, slot);
 689 | 
 690 |     // Log swapin before making resident
 691 |     printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, slot);
 692 | 
 693 |     // Ensure TLB coherence then record this resident page in FIFO.
 694 |     sfence_vma();
 695 |     fifo_enqueue(p, va);
 696 |     return mem;
 697 |   }
 698 | 
 699 |   // Not mapped yet. If instruction fault, only satisfy it if the page is part
 700 |   // of an ELF loadable segment; do not create anon executable pages.
 701 |   if (p->exec) {
 702 |     struct proghdr ph;
 703 |     ilock(p->exec);
 704 |     for (int i = 0; i < p->elf_phnum; i++) {
 705 |       if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
 706 |           != sizeof(ph)) {
 707 |         // couldn't read program header; stop scanning
 708 |         iunlock(p->exec);
 709 |         break;
 710 |       }
 711 |       if (ph.type != ELF_PROG_LOAD)
 712 |         continue;
 713 |       uint64 seg_start = ph.vaddr;
 714 |       uint64 seg_end = ph.vaddr + ph.memsz;
 715 |       if (va >= seg_start && va < seg_end) {
 716 |         // This page belongs to the segment. Allocate a physical page and read file bytes.
 717 |         mem = (uint64)kalloc();
 718 |         if (mem == 0) {
 719 |           // Memory full: log and try eviction
 720 |           printf("[pid %d] MEMFULL\n", p->pid);
 721 |           iunlock(p->exec);
 722 |           // try eviction
 723 |           extern uint64 evict_one_page(struct proc *p);
 724 |           mem = evict_one_page(p);
 725 |           if (mem == 0)
 726 |             return 0;
 727 |         }
 728 |         memset((void*)mem, 0, PGSIZE);
 729 | 
 730 |         uint64 page_offset_in_seg = va - ph.vaddr;
 731 |         uint64 file_bytes_remaining = 0;
 732 |         if (ph.filesz > page_offset_in_seg)
 733 |           file_bytes_remaining = ph.filesz - page_offset_in_seg;
 734 |         uint64 n = file_bytes_remaining < PGSIZE ? file_bytes_remaining : PGSIZE;
 735 |         if (n > 0) {
 736 |           uint64 file_off = ph.off + page_offset_in_seg;
 737 |           if (readi(p->exec, 0, mem, file_off, n) != n) {
 738 |             kfree((void*)mem);
 739 |             iunlock(p->exec);
 740 |             return 0;
 741 |           }
 742 |         }
 743 | 
 744 |         int perm = PTE_U | PTE_R;
 745 |         if (ph.flags & ELF_PROG_FLAG_EXEC) perm |= PTE_X;
 746 |         if (ph.flags & ELF_PROG_FLAG_WRITE) perm |= PTE_W;
 747 | 
 748 |         if (mappages(pagetable, va, PGSIZE, mem, perm) != 0) {
 749 |           kfree((void*)mem);
 750 |           iunlock(p->exec);
 751 |           return 0;
 752 |         }
 753 |         iunlock(p->exec);
 754 |         // Log LOADEXEC before enqueue
 755 |         printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
 756 |         // enqueue into FIFO
 757 |         fifo_enqueue(p, va);
 758 |         return mem;
 759 |       }
 760 |     }
 761 |     iunlock(p->exec);
 762 |   }
 763 | 
 764 |   // Fallback: anonymous zero page for heap loads/stores only.
 765 |   // Instruction fetch faults should not reach here (handled above).
 766 |   mem = (uint64) kalloc();
 767 |   if(mem == 0) {
 768 |     // Memory full: log and try eviction
 769 |     printf("[pid %d] MEMFULL\n", p->pid);
 770 |     // try to evict one page from this process (FIFO)
 771 |     extern uint64 evict_one_page(struct proc *p);
 772 |     mem = evict_one_page(p);
 773 |     if (mem == 0)
 774 |       return 0;
 775 |   }
 776 |   memset((void *) mem, 0, PGSIZE);
 777 |   if (mappages(pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
 778 |     kfree((void *)mem);
 779 |     return 0;
 780 |   }
 781 |   // Log ALLOC before enqueue
 782 |   printf("[pid %d] ALLOC va=0x%lx\n", p->pid, va);
 783 |   // enqueue into FIFO
 784 |   fifo_enqueue(p, va);
 785 |   return mem;
 786 | }
 787 | 
 788 | /* Helper implementations for FIFO, eviction and swap I/O */
 789 | 
 790 | /*
 791 |  * Enqueue virtual address va into process FIFO (arrival order).
 792 |  * Caller does not need to hold p->lock.
 793 |  */
 794 | uint64
 795 | fifo_enqueue(struct proc *p, uint64 va)
 796 | {
 797 |   if (p == 0)
 798 |     return 0;
 799 |   acquire(&p->lock);
 800 |   int idx = p->fifo_tail;
 801 |   int next = (p->fifo_tail + 1) % SWAP_SLOTS;
 802 |   if (next == p->fifo_head) {
 803 |     // full: drop oldest to make room
 804 |     p->fifo_head = (p->fifo_head + 1) % SWAP_SLOTS;
 805 |   }
 806 |   p->swap_fifo[idx] = va;
 807 |   p->seqmap[idx] = ++p->seq_counter;
 808 |   uint64 seq = p->seqmap[idx];
 809 |   p->fifo_tail = next;
 810 |   release(&p->lock);
 811 | 
 812 |   // Per auditing rules, every page that becomes resident must be logged.
 813 |   printf("[pid %d] RESIDENT va=0x%lx seq=%lu\n", p->pid, va, seq);
 814 |   return seq;
 815 | }
 816 | 
 817 | /*
 818 |  * Dequeue and return the next candidate VA for eviction in FIFO order.
 819 |  * Returns 0 if none available.
 820 |  * Caller must hold p->lock if required by callers; function acquires/releases lock itself.
 821 |  */
 822 | uint64
 823 | fifo_peek_and_advance(struct proc *p)
 824 | {
 825 |   if (p == 0)
 826 |     return 0;
 827 |   acquire(&p->lock);
 828 |   while (p->fifo_head != p->fifo_tail) {
 829 |     int idx = p->fifo_head;
 830 |     uint64 va = p->swap_fifo[idx];
 831 |     uint64 seq = p->seqmap[idx];
 832 |     p->fifo_head = (p->fifo_head + 1) % SWAP_SLOTS;
 833 |     // skip stale entries (not mapped or not resident)
 834 |     pte_t *pte = walk(p->pagetable, va, 0);
 835 |     if (pte && (*pte & PTE_V))
 836 |     {
 837 |       // record last victim sequence for logging by evict_one_page
 838 |       p->last_victim_seq = seq;
 839 |       release(&p->lock);
 840 |       return va;
 841 |     }
 842 |     // otherwise continue to next
 843 |   }
 844 |   release(&p->lock);
 845 |   return 0;
 846 | }
 847 | 
 848 | /*
 849 |  * Write a page to the process swap file at slot.
 850 |  * Returns 0 on success, -1 on failure.
 851 |  */
 852 | int
 853 | write_swap_slot(struct proc *p, int slot, char *kpa)
 854 | {
 855 |   if (p == 0 || p->swapfile == 0)
 856 |     return -1;
 857 | 
 858 |   begin_op();
 859 |   ilock(p->swapfile);
 860 |   uint64 off = ((uint64)slot) * PGSIZE;
 861 |   int w = writei(p->swapfile, 0, (uint64)kpa, off, PGSIZE);
 862 |   iunlock(p->swapfile);
 863 |   end_op();
 864 |   return (w == PGSIZE) ? 0 : -1;
 865 | }
 866 | 
 867 | /*
 868 |  * Read a page from the process swap file at slot into kpa.
 869 |  * Returns 0 on success, -1 on failure.
 870 |  */
 871 | 
 872 | 
 873 | /*
 874 |  * Evict one page from process p using FIFO order.
 875 |  * Returns a physical page frame address (pa) that can be reused, or 0 on failure.
 876 |  *
 877 |  * Rules:
 878 |  *  - If victim page is clean and has a valid backing in the executable segment,
 879 |  *    discard physical frame and return it for reuse.
 880 |  *  - Otherwise (dirty or no valid backing), allocate a swap slot and write the page.
 881 |  *  - If no free swap slot exists when required -> terminate process with error.
 882 |  */
 883 | uint64
 884 | evict_one_page(struct proc *p)
 885 | {
 886 |   if (p == 0)
 887 |     return 0;
 888 | 
 889 |   while (1) {
 890 |     uint64 va = fifo_peek_and_advance(p);
 891 |     if (va == 0)
 892 |       return 0; // no resident pages to evict
 893 | 
 894 |     // Log the VICTIM with sequence recorded by fifo_peek_and_advance
 895 |     printf("[pid %d] VICTIM va=0x%lx seq=%lu algo=FIFO\n", p->pid, va, p->last_victim_seq);
 896 | 
 897 |     pte_t *pte = walk(p->pagetable, va, 0);
 898 |     if (pte == 0 || (*pte & PTE_V) == 0)
 899 |       continue;
 900 | 
 901 |     uint64 pa = PTE2PA(*pte);
 902 |     int is_dirty = ((*pte & PTE_D) != 0);
 903 | 
 904 |     // Check if page belongs to an executable-backed segment with file bytes
 905 |     int has_exec_backing = 0;
 906 |     if (p->exec) {
 907 |       struct proghdr ph;
 908 |       ilock(p->exec);
 909 |       for (int i = 0; i < p->elf_phnum; i++) {
 910 |         if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
 911 |             != sizeof(ph))
 912 |           break;
 913 |         if (ph.type != ELF_PROG_LOAD)
 914 |           continue;
 915 |         uint64 seg_start = ph.vaddr;
 916 |         uint64 seg_end = ph.vaddr + ph.memsz;
 917 |         if (va >= seg_start && va < seg_end) {
 918 |           uint64 page_offset_in_seg = va - ph.vaddr;
 919 |           if (ph.filesz > page_offset_in_seg) {
 920 |             has_exec_backing = 1;
 921 |           }
 922 |           break;
 923 |         }
 924 |       }
 925 |       iunlock(p->exec);
 926 |     }
 927 | 
 928 |     // If clean and has exec backing, discard contents and reuse physical frame.
 929 |     if (!is_dirty && has_exec_backing) {
 930 |       // Log eviction and discard
 931 |       printf("[pid %d] EVICT  va=0x%lx state=clean\n", p->pid, va);
 932 |       printf("[pid %d] DISCARD va=0x%lx\n", p->pid, va);
 933 | 
 934 |       // Clear PTE and reuse pa directly (do not call kfree).
 935 |       *pte = 0;
 936 |       sfence_vma();
 937 |       return pa;
 938 |     }
 939 | 
 940 |     // Otherwise, must write to swap.
 941 |     // Log eviction as dirty (needs swapout)
 942 |     printf("[pid %d] EVICT  va=0x%lx state=dirty\n", p->pid, va);
 943 | 
 944 |     int slot = swap_slot_alloc(p);
 945 |     if (slot < 0) {
 946 |       // No free swap slots: follow required flow: SWAPFULL then KILL swap-exhausted
 947 |       printf("[pid %d] SWAPFULL\n", p->pid);
 948 |       printf("[pid %d] KILL swap-exhausted\n", p->pid);
 949 |       kexit(-1);
 950 |       return 0;
 951 |     }
 952 | 
 953 |     // Log SWAPOUT before performing write
 954 |     printf("[pid %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, va, slot);
 955 | 
 956 |     // Write the page to swap.
 957 |     if (write_swap_slot(p, slot, (char*)pa) != 0) {
 958 |       // write failed: free slot and fail
 959 |       swap_slot_free(p, slot);
 960 |       continue;
 961 |     }
 962 | 
 963 |     // Atomically update PTE to indicate swapped slot and clear valid.
 964 |     // Preserve user/read/write/exec permission bits so we can restore them on swap-in.
 965 |     int saved_perm = PTE_FLAGS(*pte) & (PTE_U | PTE_R | PTE_W | PTE_X);
 966 |     *pte = SWAP_SLOT2PTE(slot) | saved_perm;
 967 |     sfence_vma();
 968 | 
 969 |     // Return the physical page frame for reuse.
 970 |     return pa;
 971 |   }
 972 | }
 973 | 
 974 | int
 975 | ismapped(pagetable_t pagetable, uint64 va)
 976 | {
 977 |   pte_t *pte = walk(pagetable, va, 0);
 978 |   if (pte == 0) {
 979 |     return 0;
 980 |   }
 981 |   if (*pte & PTE_V){
 982 |     return 1;
 983 |   }
 984 |   return 0;
 985 | }
 986 | 
 987 | /*
 988 |  * Swap-slot allocation helpers (first-fit) for per-process swapmap.
 989 |  * Each process has SWAP_SLOTS slots (defined via SWAPMAP_BYTES in proc.h).
 990 |  *
 991 |  * swap_slot_alloc: finds the first free bit in p->swapmap, marks it used,
 992 |  * and returns the slot index (0..SWAP_SLOTS-1) or -1 on failure.
 993 |  *
 994 |  * swap_slot_free: marks a previously allocated slot as free.
 995 |  *
 996 |  * These helpers acquire p->lock internally.
 997 |  */
 998 | 
 999 | int
1000 | swap_slot_alloc(struct proc *p)
1001 | {
1002 |   if(p == 0)
1003 |     return -1;
1004 | 
1005 |   acquire(&p->lock);
1006 |   for (int byte = 0; byte < SWAPMAP_BYTES; byte++) {
1007 |     unsigned char b = p->swapmap[byte];
1008 |     if (b != 0xFF) {
1009 |       for (int bit = 0; bit < 8; bit++) {
1010 |         unsigned char mask = 1 << bit;
1011 |         if ((p->swapmap[byte] & mask) == 0) {
1012 |           p->swapmap[byte] |= mask;
1013 |           release(&p->lock);
1014 |           return byte * 8 + bit;
1015 |         }
1016 |       }
1017 |     }
1018 |   }
1019 |   release(&p->lock);
1020 |   return -1;
1021 | }
1022 | 
1023 | void
1024 | swap_slot_free(struct proc *p, int slot)
1025 | {
1026 |   if(p == 0)
1027 |     return;
1028 |   if (slot < 0 || slot >= SWAP_SLOTS)
1029 |     return;
1030 | 
1031 |   int byte = slot / 8;
1032 |   int bit = slot % 8;
1033 |   unsigned char mask = 1 << bit;
1034 | 
1035 |   acquire(&p->lock);
1036 |   p->swapmap[byte] &= ~mask;
1037 |   release(&p->lock);
1038 | }
</content>
</file>
<file><path>kernel/vm.h</path>
<content lines="1-6">
1 | #define SBRK_EAGER 1
2 | #define SBRK_LAZY  2
3 | 
4 | 
5 | 
6 | 
</content>
</file>
<file><path>kernel/exec.c</path>
<content lines="1-308">
  1 | #include "types.h"
  2 | #include "param.h"
  3 | #include "memlayout.h"
  4 | #include "riscv.h"
  5 | #include "spinlock.h"
  6 | #include "proc.h"
  7 | #include "defs.h"
  8 | #include "elf.h"
  9 | #include "fs.h"
 10 | #include "file.h"
 11 | #include "stat.h"
 12 | 
 13 | /* static int loadseg(pde_t *, uint64, struct inode *, uint, uint);
 14 | 
 15 | // map ELF permissions to PTE permission bits.
 16 | int flags2perm(int flags)
 17 | {
 18 |     int perm = 0;
 19 |     if(flags & 0x1)
 20 |       perm = PTE_X;
 21 |     if(flags & 0x2)
 22 |       perm |= PTE_W;
 23 |     return perm;
 24 | }
 25 |  */
 26 | //
 27 | // the implementation of the exec() system call
 28 | //
 29 | int
 30 | kexec(char *path, char **argv)
 31 | {
 32 |   char *s, *last;
 33 |   int i, off;
 34 |   uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
 35 |   struct elfhdr elf;
 36 |   struct inode *ip;
 37 |   struct proghdr ph;
 38 |   pagetable_t pagetable = 0, oldpagetable;
 39 |   struct proc *p = myproc();
 40 | 
 41 |   begin_op();
 42 | 
 43 |   // Open the executable file.
 44 |   if((ip = namei(path)) == 0){
 45 |     end_op();
 46 |     return -1;
 47 |   }
 48 |   ilock(ip);
 49 | 
 50 |   // Read the ELF header.
 51 |   if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
 52 |     goto bad;
 53 | 
 54 |   // Is this really an ELF file?
 55 |   if(elf.magic != ELF_MAGIC)
 56 |     goto bad;
 57 | 
 58 |   if((pagetable = proc_pagetable(p)) == 0)
 59 |     goto bad;
 60 | 
 61 |   // Record executable metadata for lazy-loading.
 62 |   // We still scan program headers to determine the overall address space size (sz),
 63 |   // but do not allocate or load program pages here. Pages will be loaded on demand
 64 |   // by vmfault().
 65 |   for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
 66 |     if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
 67 |       goto bad;
 68 |     if(ph.type != ELF_PROG_LOAD)
 69 |       continue;
 70 |     if(ph.memsz < ph.filesz)
 71 |       goto bad;
 72 |     if(ph.vaddr + ph.memsz < ph.vaddr)
 73 |       goto bad;
 74 |     if(ph.vaddr % PGSIZE != 0)
 75 |       goto bad;
 76 |     // Do not allocate physical pages for program segments here.
 77 |     // Just increase sz to cover the segment so that accesses later trigger vmfault.
 78 |     if(ph.vaddr + ph.memsz > sz)
 79 |       sz = ph.vaddr + ph.memsz;
 80 |   }
 81 | 
 82 |   // Keep a reference to the executable inode and store program-header metadata
 83 |   // so vmfault() can load pages from the executable on demand.
 84 |   // Release any previous exec reference first.
 85 |   if (p->exec)
 86 |     iput(p->exec);
 87 |   p->exec = idup(ip);
 88 |   p->elf_entry = elf.entry;
 89 |   p->elf_phoff = elf.phoff;
 90 |   p->elf_phnum = elf.phnum;
 91 | 
 92 |   // We can release and put the original locked inode; idup kept a reference.
 93 |   iunlockput(ip);
 94 |   end_op();
 95 |   ip = 0;
 96 | 
 97 |   p = myproc();
 98 |   uint64 oldsz = p->sz;
 99 | 
100 |   // Allocate some pages at the next page boundary.
101 |   // Make the first inaccessible as a stack guard.
102 |   // Use the rest as the user stack.
103 |   sz = PGROUNDUP(sz);
104 |   uint64 sz1;
105 |   if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
106 |     goto bad;
107 |   sz = sz1;
108 |   uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
109 |   sp = sz;
110 |   stackbase = sp - USERSTACK*PGSIZE;
111 | 
112 |   // Copy argument strings into new stack, remember their
113 |   // addresses in ustack[].
114 |   for(argc = 0; argv[argc]; argc++) {
115 |     if(argc >= MAXARG)
116 |       goto bad;
117 |     sp -= strlen(argv[argc]) + 1;
118 |     sp -= sp % 16; // riscv sp must be 16-byte aligned
119 |     if(sp < stackbase)
120 |       goto bad;
121 |     if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
122 |       goto bad;
123 |     ustack[argc] = sp;
124 |   }
125 |   ustack[argc] = 0;
126 | 
127 |   // push a copy of ustack[], the array of argv[] pointers.
128 |   sp -= (argc+1) * sizeof(uint64);
129 |   sp -= sp % 16;
130 |   if(sp < stackbase)
131 |     goto bad;
132 |   if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
133 |     goto bad;
134 | 
135 |   // a0 and a1 contain arguments to user main(argc, argv)
136 |   // argc is returned via the system call return
137 |   // value, which goes in a0.
138 |   p->trapframe->a1 = sp;
139 | 
140 |   // Save program name for debugging.
141 |   for(last=s=path; *s; s++)
142 |     if(*s == '/')
143 |       last = s+1;
144 |   safestrcpy(p->name, last, sizeof(p->name));
145 |     
146 |   // Commit to the user image.
147 |   oldpagetable = p->pagetable;
148 |   p->pagetable = pagetable;
149 |   p->sz = sz;
150 |   p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
151 |   p->trapframe->sp = sp; // initial stack pointer
152 | 
153 |   // Compute text/data ranges and heap/start for auditing and record in proc.
154 |   uint64 text_start = (uint64)-1, text_end = 0;
155 |   uint64 data_start = (uint64)-1, data_end = 0;
156 |   uint64 prog_end = 0;
157 |   if (p->exec) {
158 |     struct proghdr ph;
159 |     ilock(p->exec);
160 |     for (int i = 0; i < p->elf_phnum; i++) {
161 |       if (readi(p->exec, 0, (uint64)&ph, p->elf_phoff + i * sizeof(ph), sizeof(ph))
162 |           != sizeof(ph))
163 |         break;
164 |       if (ph.type != ELF_PROG_LOAD)
165 |         continue;
166 |       uint64 seg_start = ph.vaddr;
167 |       uint64 seg_end = ph.vaddr + ph.memsz;
168 |       if (ph.flags & ELF_PROG_FLAG_EXEC) {
169 |         if (text_start == (uint64)-1 || seg_start < text_start) text_start = seg_start;
170 |         if (seg_end > text_end) text_end = seg_end;
171 |       }
172 |       if (ph.flags & ELF_PROG_FLAG_WRITE) {
173 |         if (data_start == (uint64)-1 || seg_start < data_start) data_start = seg_start;
174 |         if (seg_end > data_end) data_end = seg_end;
175 |       }
176 |       if (seg_end > prog_end) prog_end = seg_end;
177 |     }
178 |     iunlock(p->exec);
179 |   }
180 |   if (text_start == (uint64)-1) text_start = 0;
181 |   if (data_start == (uint64)-1) data_start = 0;
182 |   uint64 heap_start = PGROUNDUP(prog_end);
183 | 
184 |   // Store in proc for later use by vm/tracing.
185 |   p->heap_start = heap_start;
186 |   p->stack_top = sp;
187 | 
188 |   // Auditors require exact init log format.
189 |   printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
190 |          p->pid, text_start, text_end, data_start, data_end, heap_start, sp);
191 | 
192 |   //
193 |   // Create a per-process swap file in the root: "/pgswpNNNNN"
194 |   // Must succeed for exec to succeed (simple and robust).
195 |   //
196 |   {
197 |     char pathsw[MAXPATH];
198 |     char name[DIRSIZ];
199 |     int d;
200 |     int pid = p->pid;
201 |     // build "/pgswp" + 5 digits
202 |     pathsw[0] = '/'; pathsw[1] = 'p'; pathsw[2] = 'g'; pathsw[3] = 's'; pathsw[4] = 'w'; pathsw[5] = 'p';
203 |     // fill 5 digits (leading zeros)
204 |     int tmp = pid;
205 |     char digs[5];
206 |     for(d = 4; d >= 0; d--){
207 |       digs[d] = '0' + (tmp % 10);
208 |       tmp /= 10;
209 |     }
210 |     for(d = 0; d < 5; d++)
211 |       pathsw[6 + d] = digs[d];
212 |     pathsw[11] = 0;
213 | 
214 |     begin_op();
215 |     struct inode *dp;
216 |     struct inode *ipexist;
217 |     uint off;
218 |     if((dp = nameiparent(pathsw, name)) == 0){
219 |       end_op();
220 |       goto bad;
221 |     }
222 |     ilock(dp);
223 | 
224 |     // If a file with same name exists, remove it first.
225 |     if((ipexist = dirlookup(dp, name, &off)) != 0){
226 |       ilock(ipexist);
227 |       struct dirent de;
228 |       memset(&de, 0, sizeof(de));
229 |       if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
230 |         panic("exec: create_swapfile writei");
231 |       if(ipexist->type == T_DIR){
232 |         iunlockput(ipexist);
233 |         iunlockput(dp);
234 |         end_op();
235 |         goto bad;
236 |       }
237 |       ipexist->nlink--;
238 |       iupdate(ipexist);
239 |       iunlockput(ipexist);
240 |     }
241 | 
242 |     // allocate inode for swap file
243 |     struct inode *swi = ialloc(dp->dev, T_FILE);
244 |     if(swi == 0){
245 |       iunlockput(dp);
246 |       end_op();
247 |       goto bad;
248 |     }
249 |     ilock(swi);
250 |     swi->nlink = 1;
251 |     iupdate(swi);
252 | 
253 |     if(dirlink(dp, name, swi->inum) < 0){
254 |       // failure - undo
255 |       swi->nlink = 0;
256 |       iupdate(swi);
257 |       iunlockput(swi);
258 |       iunlockput(dp);
259 |       end_op();
260 |       goto bad;
261 |     }
262 |     iunlockput(dp);
263 | 
264 |     // store reference in process (keep inode referenced)
265 |     p->swapfile = swi;
266 |     // unlock the inode but keep reference
267 |     iunlock(swi);
268 |     end_op();
269 |   }
270 | 
271 |   proc_freepagetable(oldpagetable, oldsz);
272 | 
273 |   return argc; // this ends up in a0, the first argument to main(argc, argv)
274 | 
275 |  bad:
276 |   if(pagetable)
277 |     proc_freepagetable(pagetable, sz);
278 |   if(ip){
279 |     iunlockput(ip);
280 |     end_op();
281 |   }
282 |   return -1;
283 | }
284 | 
285 | // Load an ELF program segment into pagetable at virtual address va.
286 | // va must be page-aligned
287 | // and the pages from va to va+sz must already be mapped.
288 | // Returns 0 on success, -1 on failure.
289 | /*static int
290 | loadseg(pagetable_t pagetable, uint64 va, struct inode *ip, uint offset, uint sz)
291 | {
292 |   uint i, n;
293 |   uint64 pa;
294 | 
295 |   for(i = 0; i < sz; i += PGSIZE){
296 |     pa = walkaddr(pagetable, va + i);
297 |     if(pa == 0)
298 |       panic("loadseg: address should exist");
299 |     if(sz - i < PGSIZE)
300 |       n = sz - i;
301 |     else
302 |       n = PGSIZE;
303 |     if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
304 |       return -1;
305 |   }
306 |   
307 |   return 0;
308 | } */
</content>
</file>
<file><path>kernel/proc.c</path>
<content lines="1-785">
  1 | #include "types.h"
  2 | #include "param.h"
  3 | #include "memlayout.h"
  4 | #include "riscv.h"
  5 | #include "spinlock.h"
  6 | #include "proc.h"
  7 | #include "defs.h"
  8 | #include "sleeplock.h"
  9 | #include "fs.h"
 10 | #include "file.h"
 11 | #include "stat.h"
 12 | 
 13 | struct cpu cpus[NCPU];
 14 | 
 15 | struct proc proc[NPROC];
 16 | 
 17 | struct proc *initproc;
 18 | 
 19 | int nextpid = 1;
 20 | struct spinlock pid_lock;
 21 | 
 22 | extern void forkret(void);
 23 | static void freeproc(struct proc *p);
 24 | 
 25 | extern char trampoline[]; // trampoline.S
 26 | 
 27 | // helps ensure that wakeups of wait()ing
 28 | // parents are not lost. helps obey the
 29 | // memory model when using p->parent.
 30 | // must be acquired before any p->lock.
 31 | struct spinlock wait_lock;
 32 | 
 33 | // Allocate a page for each process's kernel stack.
 34 | // Map it high in memory, followed by an invalid
 35 | // guard page.
 36 | void
 37 | proc_mapstacks(pagetable_t kpgtbl)
 38 | {
 39 |   struct proc *p;
 40 |   
 41 |   for(p = proc; p < &proc[NPROC]; p++) {
 42 |     char *pa = kalloc();
 43 |     if(pa == 0)
 44 |       panic("kalloc");
 45 |     uint64 va = KSTACK((int) (p - proc));
 46 |     kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
 47 |   }
 48 | }
 49 | 
 50 | // initialize the proc table.
 51 | void
 52 | procinit(void)
 53 | {
 54 |   struct proc *p;
 55 |   
 56 |   initlock(&pid_lock, "nextpid");
 57 |   initlock(&wait_lock, "wait_lock");
 58 |   for(p = proc; p < &proc[NPROC]; p++) {
 59 |       initlock(&p->lock, "proc");
 60 |       p->state = UNUSED;
 61 |       p->kstack = KSTACK((int) (p - proc));
 62 |       // Initialize swap & logging metadata
 63 |       p->swapfile = 0;
 64 |       memset(p->swapmap, 0, sizeof(p->swapmap));
 65 |       memset(p->seqmap, 0, sizeof(p->seqmap));
 66 |       p->fifo_head = 0;
 67 |       p->fifo_tail = 0;
 68 |       p->seq_counter = 0;
 69 |       p->last_victim_seq = 0;
 70 |       p->heap_start = 0;
 71 |       p->stack_top = 0;
 72 |   }
 73 | }
 74 | 
 75 | // Must be called with interrupts disabled,
 76 | // to prevent race with process being moved
 77 | // to a different CPU.
 78 | int
 79 | cpuid()
 80 | {
 81 |   int id = r_tp();
 82 |   return id;
 83 | }
 84 | 
 85 | // Return this CPU's cpu struct.
 86 | // Interrupts must be disabled.
 87 | struct cpu*
 88 | mycpu(void)
 89 | {
 90 |   int id = cpuid();
 91 |   struct cpu *c = &cpus[id];
 92 |   return c;
 93 | }
 94 | 
 95 | // Return the current struct proc *, or zero if none.
 96 | struct proc*
 97 | myproc(void)
 98 | {
 99 |   push_off();
100 |   struct cpu *c = mycpu();
101 |   struct proc *p = c->proc;
102 |   pop_off();
103 |   return p;
104 | }
105 | 
106 | int
107 | allocpid()
108 | {
109 |   int pid;
110 |   
111 |   acquire(&pid_lock);
112 |   pid = nextpid;
113 |   nextpid = nextpid + 1;
114 |   release(&pid_lock);
115 | 
116 |   return pid;
117 | }
118 | 
119 | // Look in the process table for an UNUSED proc.
120 | // If found, initialize state required to run in the kernel,
121 | // and return with p->lock held.
122 | // If there are no free procs, or a memory allocation fails, return 0.
123 | static struct proc*
124 | allocproc(void)
125 | {
126 |   struct proc *p;
127 | 
128 |   for(p = proc; p < &proc[NPROC]; p++) {
129 |     acquire(&p->lock);
130 |     if(p->state == UNUSED) {
131 |       goto found;
132 |     } else {
133 |       release(&p->lock);
134 |     }
135 |   }
136 |   return 0;
137 | 
138 | found:
139 |   p->pid = allocpid();
140 |   p->state = USED;
141 | 
142 |   // Allocate a trapframe page.
143 |   if((p->trapframe = (struct trapframe *)kalloc()) == 0){
144 |     freeproc(p);
145 |     release(&p->lock);
146 |     return 0;
147 |   }
148 | 
149 |   // An empty user page table.
150 |   p->pagetable = proc_pagetable(p);
151 |   if(p->pagetable == 0){
152 |     freeproc(p);
153 |     release(&p->lock);
154 |     return 0;
155 |   }
156 | 
157 |   // Set up new context to start executing at forkret,
158 |   // which returns to user space.
159 |   memset(&p->context, 0, sizeof(p->context));
160 |   p->context.ra = (uint64)forkret;
161 |   p->context.sp = p->kstack + PGSIZE;
162 | 
163 |   // Initialize per-process swap metadata.
164 |   p->swapfile = 0;
165 |   memset(p->swapmap, 0, sizeof(p->swapmap));
166 |   
167 |   return p;
168 | }
169 | 
170 | // free a proc structure and the data hanging from it,
171 | // including user pages.
172 | // p->lock must be held.
173 | static void
174 | freeproc(struct proc *p)
175 | {
176 |   if(p->trapframe)
177 |     kfree((void*)p->trapframe);
178 |   p->trapframe = 0;
179 |   if(p->pagetable)
180 |     proc_freepagetable(p->pagetable, p->sz);
181 |   p->pagetable = 0;
182 |   p->sz = 0;
183 | 
184 |   // drop reference to executable inode if present
185 |   if (p->exec) {
186 |     iput(p->exec);
187 |     p->exec = 0;
188 |   }
189 | 
190 |   // drop reference to swapfile inode if present
191 |   if (p->swapfile) {
192 |     // iput may free the inode; do it inside a filesystem transaction.
193 |     begin_op();
194 |     iput(p->swapfile);
195 |     p->swapfile = 0;
196 |     end_op();
197 |   }
198 |   // clear swapmap
199 |   memset(p->swapmap, 0, sizeof(p->swapmap));
200 |   
201 |   p->pid = 0;
202 |   p->parent = 0;
203 |   p->name[0] = 0;
204 |   p->chan = 0;
205 |   p->killed = 0;
206 |   p->xstate = 0;
207 |   p->state = UNUSED;
208 | }
209 | 
210 | // Create a user page table for a given process, with no user memory,
211 | // but with trampoline and trapframe pages.
212 | pagetable_t
213 | proc_pagetable(struct proc *p)
214 | {
215 |   pagetable_t pagetable;
216 | 
217 |   // An empty page table.
218 |   pagetable = uvmcreate();
219 |   if(pagetable == 0)
220 |     return 0;
221 | 
222 |   // map the trampoline code (for system call return)
223 |   // at the highest user virtual address.
224 |   // only the supervisor uses it, on the way
225 |   // to/from user space, so not PTE_U.
226 |   if(mappages(pagetable, TRAMPOLINE, PGSIZE,
227 |               (uint64)trampoline, PTE_R | PTE_X) < 0){
228 |     uvmfree(pagetable, 0);
229 |     return 0;
230 |   }
231 | 
232 |   // map the trapframe page just below the trampoline page, for
233 |   // trampoline.S.
234 |   if(mappages(pagetable, TRAPFRAME, PGSIZE,
235 |               (uint64)(p->trapframe), PTE_R | PTE_W) < 0){
236 |     uvmunmap(pagetable, TRAMPOLINE, 1, 0);
237 |     uvmfree(pagetable, 0);
238 |     return 0;
239 |   }
240 | 
241 |   return pagetable;
242 | }
243 | 
244 | // Free a process's page table, and free the
245 | // physical memory it refers to.
246 | void
247 | proc_freepagetable(pagetable_t pagetable, uint64 sz)
248 | {
249 |   uvmunmap(pagetable, TRAMPOLINE, 1, 0);
250 |   uvmunmap(pagetable, TRAPFRAME, 1, 0);
251 |   uvmfree(pagetable, sz);
252 | }
253 | 
254 | // Set up first user process.
255 | void
256 | userinit(void)
257 | {
258 |   struct proc *p;
259 | 
260 |   p = allocproc();
261 |   initproc = p;
262 |   
263 |   p->cwd = namei("/");
264 | 
265 |   p->state = RUNNABLE;
266 | 
267 |   release(&p->lock);
268 | }
269 | 
270 | // Grow or shrink user memory by n bytes.
271 | // Return 0 on success, -1 on failure.
272 | int
273 | growproc(int n)
274 | {
275 |   uint64 sz;
276 |   struct proc *p = myproc();
277 | 
278 |   sz = p->sz;
279 |   if(n > 0){
280 |     if(sz + n > TRAPFRAME) {
281 |       return -1;
282 |     }
283 |     if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
284 |       return -1;
285 |     }
286 |   } else if(n < 0){
287 |     sz = uvmdealloc(p->pagetable, sz, sz + n);
288 |   }
289 |   p->sz = sz;
290 |   return 0;
291 | }
292 | 
293 | // Create a new process, copying the parent.
294 | // Sets up child kernel stack to return as if from fork() system call.
295 | int
296 | kfork(void)
297 | {
298 |   int i, pid;
299 |   struct proc *np;
300 |   struct proc *p = myproc();
301 | 
302 |   // Allocate process.
303 |   if((np = allocproc()) == 0){
304 |     return -1;
305 |   }
306 | 
307 |   // Copy user memory from parent to child.
308 |   if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
309 |     freeproc(np);
310 |     release(&np->lock);
311 |     return -1;
312 |   }
313 |   np->sz = p->sz;
314 | 
315 |   // copy saved user registers.
316 |   *(np->trapframe) = *(p->trapframe);
317 | 
318 |   // Cause fork to return 0 in the child.
319 |   np->trapframe->a0 = 0;
320 | 
321 |   // increment reference counts on open file descriptors.
322 |   for(i = 0; i < NOFILE; i++)
323 |     if(p->ofile[i])
324 |       np->ofile[i] = filedup(p->ofile[i]);
325 |   np->cwd = idup(p->cwd);
326 | 
327 |   // Duplicate executable metadata so child can lazy-load same segments.
328 |   if (p->exec) {
329 |     np->exec = idup(p->exec);
330 |     np->elf_entry = p->elf_entry;
331 |     np->elf_phoff = p->elf_phoff;
332 |     np->elf_phnum = p->elf_phnum;
333 |   } else {
334 |     np->exec = 0;
335 |     np->elf_entry = 0;
336 |     np->elf_phoff = 0;
337 |     np->elf_phnum = 0;
338 |   }
339 | 
340 |   safestrcpy(np->name, p->name, sizeof(p->name));
341 | 
342 |   pid = np->pid;
343 | 
344 |   release(&np->lock);
345 | 
346 |   acquire(&wait_lock);
347 |   np->parent = p;
348 |   release(&wait_lock);
349 | 
350 |   acquire(&np->lock);
351 |   np->state = RUNNABLE;
352 |   release(&np->lock);
353 | 
354 |   return pid;
355 | }
356 | 
357 | // Pass p's abandoned children to init.
358 | // Caller must hold wait_lock.
359 | void
360 | reparent(struct proc *p)
361 | {
362 |   struct proc *pp;
363 | 
364 |   for(pp = proc; pp < &proc[NPROC]; pp++){
365 |     if(pp->parent == p){
366 |       pp->parent = initproc;
367 |       wakeup(initproc);
368 |     }
369 |   }
370 | }
371 | 
372 | // Exit the current process.  Does not return.
373 | // An exited process remains in the zombie state
374 | // until its parent calls wait().
375 | void
376 | kexit(int status)
377 | {
378 |   struct proc *p = myproc();
379 | 
380 |   if(p == initproc)
381 |     panic("init exiting");
382 | 
383 |   // Close all open files.
384 |   for(int fd = 0; fd < NOFILE; fd++){
385 |     if(p->ofile[fd]){
386 |       struct file *f = p->ofile[fd];
387 |       fileclose(f);
388 |       p->ofile[fd] = 0;
389 |     }
390 |   }
391 | 
392 |   begin_op();
393 |   iput(p->cwd);
394 |   end_op();
395 |   p->cwd = 0;
396 | 
397 |   // Remove per-process swap file if it exists: "/pgswpNNNNN"
398 |   if (p->swapfile) {
399 |     char pathsw[MAXPATH];
400 |     char name[DIRSIZ];
401 |     int d;
402 |     int pid = p->pid;
403 |     // build "/pgswp" + 5 digits
404 |     pathsw[0] = '/'; pathsw[1] = 'p'; pathsw[2] = 'g'; pathsw[3] = 's'; pathsw[4] = 'w'; pathsw[5] = 'p';
405 |     int tmp = pid;
406 |     char digs[5];
407 |     for(d = 4; d >= 0; d--){
408 |       digs[d] = '0' + (tmp % 10);
409 |       tmp /= 10;
410 |     }
411 |     for(d = 0; d < 5; d++)
412 |       pathsw[6 + d] = digs[d];
413 |     pathsw[11] = 0;
414 | 
415 |     begin_op();
416 |     struct inode *dp;
417 |     struct inode *ip;
418 |     uint off;
419 |     if ((dp = nameiparent(pathsw, name)) != 0) {
420 |       ilock(dp);
421 |       if ((ip = dirlookup(dp, name, &off)) != 0) {
422 |         ilock(ip);
423 |         // remove dir entry
424 |         struct dirent de;
425 |         memset(&de, 0, sizeof(de));
426 |         if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
427 |           panic("kexit: remove swapfile writei");
428 |         if (ip->type != T_DIR) {
429 |           ip->nlink--;
430 |           iupdate(ip);
431 |         }
432 |         iunlockput(ip);
433 |       }
434 |       iunlockput(dp);
435 |     }
436 | 
437 |     // drop our held reference to the swapfile inode INSIDE transaction
438 |     iput(p->swapfile);
439 |     p->swapfile = 0;
440 |     end_op();
441 |   }
442 | 
443 |   acquire(&wait_lock);
444 | 
445 |   // Give any children to init.
446 |   reparent(p);
447 | 
448 |   // Parent might be sleeping in wait().
449 |   wakeup(p->parent);
450 |   
451 |   acquire(&p->lock);
452 | 
453 |   p->xstate = status;
454 |   p->state = ZOMBIE;
455 | 
456 |   release(&wait_lock);
457 | 
458 |   // Jump into the scheduler, never to return.
459 |   sched();
460 |   panic("zombie exit");
461 | }
462 | 
463 | // Wait for a child process to exit and return its pid.
464 | // Return -1 if this process has no children.
465 | int
466 | kwait(uint64 addr)
467 | {
468 |   struct proc *pp;
469 |   int havekids, pid;
470 |   struct proc *p = myproc();
471 | 
472 |   acquire(&wait_lock);
473 | 
474 |   for(;;){
475 |     // Scan through table looking for exited children.
476 |     havekids = 0;
477 |     for(pp = proc; pp < &proc[NPROC]; pp++){
478 |       if(pp->parent == p){
479 |         // make sure the child isn't still in exit() or swtch().
480 |         acquire(&pp->lock);
481 | 
482 |         havekids = 1;
483 |         if(pp->state == ZOMBIE){
484 |           // Found one.
485 |           pid = pp->pid;
486 |           if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
487 |                                   sizeof(pp->xstate)) < 0) {
488 |             release(&pp->lock);
489 |             release(&wait_lock);
490 |             return -1;
491 |           }
492 |           freeproc(pp);
493 |           release(&pp->lock);
494 |           release(&wait_lock);
495 |           return pid;
496 |         }
497 |         release(&pp->lock);
498 |       }
499 |     }
500 | 
501 |     // No point waiting if we don't have any children.
502 |     if(!havekids || killed(p)){
503 |       release(&wait_lock);
504 |       return -1;
505 |     }
506 |     
507 |     // Wait for a child to exit.
508 |     sleep(p, &wait_lock);  //DOC: wait-sleep
509 |   }
510 | }
511 | 
512 | // Per-CPU process scheduler.
513 | // Each CPU calls scheduler() after setting itself up.
514 | // Scheduler never returns.  It loops, doing:
515 | //  - choose a process to run.
516 | //  - swtch to start running that process.
517 | //  - eventually that process transfers control
518 | //    via swtch back to the scheduler.
519 | void
520 | scheduler(void)
521 | {
522 |   struct proc *p;
523 |   struct cpu *c = mycpu();
524 | 
525 |   c->proc = 0;
526 |   for(;;){
527 |     // The most recent process to run may have had interrupts
528 |     // turned off; enable them to avoid a deadlock if all
529 |     // processes are waiting. Then turn them back off
530 |     // to avoid a possible race between an interrupt
531 |     // and wfi.
532 |     intr_on();
533 |     intr_off();
534 | 
535 |     int found = 0;
536 |     for(p = proc; p < &proc[NPROC]; p++) {
537 |       acquire(&p->lock);
538 |       if(p->state == RUNNABLE) {
539 |         // Switch to chosen process.  It is the process's job
540 |         // to release its lock and then reacquire it
541 |         // before jumping back to us.
542 |         p->state = RUNNING;
543 |         c->proc = p;
544 |         swtch(&c->context, &p->context);
545 | 
546 |         // Process is done running for now.
547 |         // It should have changed its p->state before coming back.
548 |         c->proc = 0;
549 |         found = 1;
550 |       }
551 |       release(&p->lock);
552 |     }
553 |     if(found == 0) {
554 |       // nothing to run; stop running on this core until an interrupt.
555 |       asm volatile("wfi");
556 |     }
557 |   }
558 | }
559 | 
560 | // Switch to scheduler.  Must hold only p->lock
561 | // and have changed proc->state. Saves and restores
562 | // intena because intena is a property of this
563 | // kernel thread, not this CPU. It should
564 | // be proc->intena and proc->noff, but that would
565 | // break in the few places where a lock is held but
566 | // there's no process.
567 | void
568 | sched(void)
569 | {
570 |   int intena;
571 |   struct proc *p = myproc();
572 | 
573 |   if(!holding(&p->lock))
574 |     panic("sched p->lock");
575 |   if(mycpu()->noff != 1)
576 |     panic("sched locks");
577 |   if(p->state == RUNNING)
578 |     panic("sched RUNNING");
579 |   if(intr_get())
580 |     panic("sched interruptible");
581 | 
582 |   intena = mycpu()->intena;
583 |   swtch(&p->context, &mycpu()->context);
584 |   mycpu()->intena = intena;
585 | }
586 | 
587 | // Give up the CPU for one scheduling round.
588 | void
589 | yield(void)
590 | {
591 |   struct proc *p = myproc();
592 |   acquire(&p->lock);
593 |   p->state = RUNNABLE;
594 |   sched();
595 |   release(&p->lock);
596 | }
597 | 
598 | // A fork child's very first scheduling by scheduler()
599 | // will swtch to forkret.
600 | void
601 | forkret(void)
602 | {
603 |   extern char userret[];
604 |   static int first = 1;
605 |   struct proc *p = myproc();
606 | 
607 |   // Still holding p->lock from scheduler.
608 |   release(&p->lock);
609 | 
610 |   if (first) {
611 |     // File system initialization must be run in the context of a
612 |     // regular process (e.g., because it calls sleep), and thus cannot
613 |     // be run from main().
614 |     fsinit(ROOTDEV);
615 | 
616 |     first = 0;
617 |     // ensure other cores see first=0.
618 |     __sync_synchronize();
619 | 
620 |     // We can invoke kexec() now that file system is initialized.
621 |     // Put the return value (argc) of kexec into a0.
622 |     p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
623 |     if (p->trapframe->a0 == -1) {
624 |       panic("exec");
625 |     }
626 |   }
627 | 
628 |   // return to user space, mimicing usertrap()'s return.
629 |   prepare_return();
630 |   uint64 satp = MAKE_SATP(p->pagetable);
631 |   uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
632 |   ((void (*)(uint64))trampoline_userret)(satp);
633 | }
634 | 
635 | // Sleep on channel chan, releasing condition lock lk.
636 | // Re-acquires lk when awakened.
637 | void
638 | sleep(void *chan, struct spinlock *lk)
639 | {
640 |   struct proc *p = myproc();
641 |   
642 |   // Must acquire p->lock in order to
643 |   // change p->state and then call sched.
644 |   // Once we hold p->lock, we can be
645 |   // guaranteed that we won't miss any wakeup
646 |   // (wakeup locks p->lock),
647 |   // so it's okay to release lk.
648 | 
649 |   acquire(&p->lock);  //DOC: sleeplock1
650 |   release(lk);
651 | 
652 |   // Go to sleep.
653 |   p->chan = chan;
654 |   p->state = SLEEPING;
655 | 
656 |   sched();
657 | 
658 |   // Tidy up.
659 |   p->chan = 0;
660 | 
661 |   // Reacquire original lock.
662 |   release(&p->lock);
663 |   acquire(lk);
664 | }
665 | 
666 | // Wake up all processes sleeping on channel chan.
667 | // Caller should hold the condition lock.
668 | void
669 | wakeup(void *chan)
670 | {
671 |   struct proc *p;
672 | 
673 |   for(p = proc; p < &proc[NPROC]; p++) {
674 |     if(p != myproc()){
675 |       acquire(&p->lock);
676 |       if(p->state == SLEEPING && p->chan == chan) {
677 |         p->state = RUNNABLE;
678 |       }
679 |       release(&p->lock);
680 |     }
681 |   }
682 | }
683 | 
684 | // Kill the process with the given pid.
685 | // The victim won't exit until it tries to return
686 | // to user space (see usertrap() in trap.c).
687 | int
688 | kkill(int pid)
689 | {
690 |   struct proc *p;
691 | 
692 |   for(p = proc; p < &proc[NPROC]; p++){
693 |     acquire(&p->lock);
694 |     if(p->pid == pid){
695 |       p->killed = 1;
696 |       if(p->state == SLEEPING){
697 |         // Wake process from sleep().
698 |         p->state = RUNNABLE;
699 |       }
700 |       release(&p->lock);
701 |       return 0;
702 |     }
703 |     release(&p->lock);
704 |   }
705 |   return -1;
706 | }
707 | 
708 | void
709 | setkilled(struct proc *p)
710 | {
711 |   acquire(&p->lock);
712 |   p->killed = 1;
713 |   release(&p->lock);
714 | }
715 | 
716 | int
717 | killed(struct proc *p)
718 | {
719 |   int k;
720 |   
721 |   acquire(&p->lock);
722 |   k = p->killed;
723 |   release(&p->lock);
724 |   return k;
725 | }
726 | 
727 | // Copy to either a user address, or kernel address,
728 | // depending on usr_dst.
729 | // Returns 0 on success, -1 on error.
730 | int
731 | either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
732 | {
733 |   struct proc *p = myproc();
734 |   if(user_dst){
735 |     return copyout(p->pagetable, dst, src, len);
736 |   } else {
737 |     memmove((char *)dst, src, len);
738 |     return 0;
739 |   }
740 | }
741 | 
742 | // Copy from either a user address, or kernel address,
743 | // depending on usr_src.
744 | // Returns 0 on success, -1 on error.
745 | int
746 | either_copyin(void *dst, int user_src, uint64 src, uint64 len)
747 | {
748 |   struct proc *p = myproc();
749 |   if(user_src){
750 |     return copyin(p->pagetable, dst, src, len);
751 |   } else {
752 |     memmove(dst, (char*)src, len);
753 |     return 0;
754 |   }
755 | }
756 | 
757 | // Print a process listing to console.  For debugging.
758 | // Runs when user types ^P on console.
759 | // No lock to avoid wedging a stuck machine further.
760 | void
761 | procdump(void)
762 | {
763 |   static char *states[] = {
764 |   [UNUSED]    "unused",
765 |   [USED]      "used",
766 |   [SLEEPING]  "sleep ",
767 |   [RUNNABLE]  "runble",
768 |   [RUNNING]   "run   ",
769 |   [ZOMBIE]    "zombie"
770 |   };
771 |   struct proc *p;
772 |   char *state;
773 | 
774 |   printf("\n");
775 |   for(p = proc; p < &proc[NPROC]; p++){
776 |     if(p->state == UNUSED)
777 |       continue;
778 |     if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
779 |       state = states[p->state];
780 |     else
781 |       state = "???";
782 |     printf("%d %s %s", p->pid, state, p->name);
783 |     printf("\n");
784 |   }
785 | }
</content>
</file>
</files>
<environment_details>
# VSCode Visible Files
kernel/vm.c,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/0,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/1,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/2,../../../../../request_0f70d1c0-331f-4183-8027-cb79614b30e5/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/1,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/2

# VSCode Open Tabs
user/ulib.c,user/swaptest.c,user/memstat_test.c,kernel/sysproc.c,kernel/proc.h,kernel/proc.c,kernel/exec.c,kernel/fs.h,kernel/memstat.h,kernel/syscall.h,kernel/syscall.c,user/usys.pl,user/user.h,Makefile,kernel/memlayout.h,kernel/param.h,kernel/file.h,kernel/sleeplock.h,kernel/log.c,kernel/riscv.h

# Current Time
Current time in ISO 8601 UTC format: 2025-10-18T13:13:37.776Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>ask</slug>
<name>❓ Ask</name>
<model>gpt-5-mini</model>
You have not created a todo list yet. Create one with `update_todo_list` if your task is complicated or involves multiple steps.
</environment_details>

---

**Assistant:**

<list_code_definition_names>
<path>kernel/</path>
</list_code_definition_names>

---

**User:**

[list_code_definition_names for 'kernel/'] Result:
# bio.c
26--34 | struct {
1--151 | // Buffer cache.

# buf.h
1--11 | struct buf {

# console.c
45--54 | struct {
1--198 | //

# elf.h
6--22 | struct elfhdr {
1--43 | // Format of an ELF executable file
25--34 | struct proghdr {

# file.c
17--20 | struct {
1--179 | //

# file.h
3--12 | struct file {
1--43 | #include "sleeplock.h"
19--32 | struct inode {
35--38 | struct devsw {

# fs.c
177--180 | struct {
1--720 | // File system implementation.  Five layers:

# fs.h
14--23 |  struct superblock {
1--61 | // On-disk file system format.
32--39 | struct dinode {
58--61 | struct dirent {

# kalloc.c
21--24 | struct {
1--82 | // Physical memory allocator, for user processes,

# log.c
35--38 | struct logheader {
1--236 | #include "types.h"
40--47 | struct log {

# memstat.h
15--21 | struct page_stat {
3--32 | #ifndef _MEMSTAT_H_
23--30 | struct proc_mem_stat {

# pipe.c
13--20 | struct pipe {
1--134 | #include "types.h"

# proc.c
763--770 |   static char *states[] = {
762--785 | {

# proc.h
5--22 | struct context {
1--149 | #define SWAPMAP_BYTES 1024
25--30 | struct cpu {
46--83 | struct trapframe {
88--139 | struct proc {

# sleeplock.h
4--11 | struct sleeplock {
1--11 | #include "spinlock.h"

# spinlock.h
2--8 | struct spinlock {
1--8 | // Mutual exclusion lock.

# stat.h
5--11 | struct stat {
1--11 | #define T_DIR     1   // Directory

# syscall.c
108--131 | static uint64 (*syscalls[])(void) = {
1--149 | #include "types.h"

# virtio_disk.c
22--59 | static struct disk {
1--327 | //

# virtio.h
53--58 | struct virtq_desc {
1--96 | //
63--68 | struct virtq_avail {
72--75 | struct virtq_used_elem {
77--81 | struct virtq_used {
92--96 | struct virtio_blk_req {


<environment_details>
# VSCode Visible Files
kernel/vm.c,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/0,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/1,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/2,../../../../../request_0f70d1c0-331f-4183-8027-cb79614b30e5/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/1,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/2

# VSCode Open Tabs
user/ulib.c,user/swaptest.c,user/memstat_test.c,kernel/sysproc.c,kernel/proc.h,kernel/proc.c,kernel/exec.c,kernel/fs.h,kernel/memstat.h,kernel/syscall.h,kernel/syscall.c,user/usys.pl,user/user.h,Makefile,kernel/memlayout.h,kernel/param.h,kernel/file.h,kernel/sleeplock.h,kernel/log.c,kernel/riscv.h

# Current Time
Current time in ISO 8601 UTC format: 2025-10-18T13:13:51.582Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>ask</slug>
<name>❓ Ask</name>
<model>gpt-5-mini</model>
You have not created a todo list yet. Create one with `update_todo_list` if your task is complicated or involves multiple steps.
</environment_details>

---

**Assistant:**

<list_files>
<path>kernel/</path>
<recursive>false</recursive>
</list_files>

---

**User:**

[list_files for 'kernel/'] Result:
bio.c
bio.d
bio.o
buf.h
console.c
console.d
console.o
defs.h
elf.h
entry.o
entry.S
exec.c
exec.d
exec.o
fcntl.h
file.c
file.d
file.h
file.o
fs.c
fs.d
fs.h
fs.o
kalloc.c
kalloc.d
kalloc.o
kernel
kernel.asm
kernel.ld
kernel.sym
kernelvec.o
kernelvec.S
log.c
log.d
log.o
main.c
main.d
main.o
memlayout.h
memstat.h
param.h
pipe.c
pipe.d
pipe.o
plic.c
plic.d
plic.o
printf.c
printf.d
printf.o
proc.c
proc.d
proc.h
proc.o
riscv.h
sleeplock.c
sleeplock.d
sleeplock.h
sleeplock.o
spinlock.c
spinlock.d
spinlock.h
spinlock.o
start.c
start.d
start.o
stat.h
string.c
string.d
string.o
swtch.o
swtch.S
syscall.c
syscall.d
syscall.h
syscall.o
sysfile.c
sysfile.d
sysfile.o
sysproc.c
sysproc.d
sysproc.o
trampoline.o
trampoline.S
trap.c
trap.d
trap.o
types.h
uart.c
uart.d
uart.o
virtio_disk.c
virtio_disk.d
virtio_disk.o
virtio.h
vm.c
vm.d
vm.h
vm.o
<environment_details>
# VSCode Visible Files
kernel/vm.c,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/0,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/1,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/2,../../../../../request_0f70d1c0-331f-4183-8027-cb79614b30e5/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/1,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/2

# VSCode Open Tabs
user/ulib.c,user/swaptest.c,user/memstat_test.c,kernel/sysproc.c,kernel/proc.h,kernel/proc.c,kernel/exec.c,kernel/fs.h,kernel/memstat.h,kernel/syscall.h,kernel/syscall.c,user/usys.pl,user/user.h,Makefile,kernel/memlayout.h,kernel/param.h,kernel/file.h,kernel/sleeplock.h,kernel/log.c,kernel/riscv.h

# Current Time
Current time in ISO 8601 UTC format: 2025-10-18T13:14:06.508Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>ask</slug>
<name>❓ Ask</name>
<model>gpt-5-mini</model>
You have not created a todo list yet. Create one with `update_todo_list` if your task is complicated or involves multiple steps.
</environment_details>

---

**Assistant:**

<ask_followup_question>
<question>Which level of detail do you want for the memory-layout review?</question>
<follow_up>
  <suggest>Concise: tell me whether the user stack is above the heap, with a short 3-line rationale</suggest>
  <suggest mode="architect">Detailed: annotated memory map + key code citations (show file:line links) and a Mermaid diagram</suggest>
  <suggest>Trace: step-through of the relevant functions (exec.c, vm.c, proc.c) with exact line pointers</suggest>
</follow_up>
</ask_followup_question>

---

**User:**

[ask_followup_question for 'Which level of detail do you want for the memory-layout review?'] Result:
<answer>
Concise: tell me whether the user stack is above the heap, with a short 3-line rationale
</answer>
<environment_details>
# VSCode Visible Files
kernel/vm.c,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/0,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/1,../../../../../response_0fb3ac39-d8ad-45d1-a191-84bc314e4b88/2,../../../../../request_0f70d1c0-331f-4183-8027-cb79614b30e5/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/0,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/1,../../../../../response_b50fc183-a101-4a0f-abd8-697d1249a5f8/2

# VSCode Open Tabs
user/ulib.c,user/swaptest.c,user/memstat_test.c,kernel/sysproc.c,kernel/proc.h,kernel/proc.c,kernel/exec.c,kernel/fs.h,kernel/memstat.h,kernel/syscall.h,kernel/syscall.c,user/usys.pl,user/user.h,Makefile,kernel/memlayout.h,kernel/param.h,kernel/file.h,kernel/sleeplock.h,kernel/log.c,kernel/riscv.h

# Current Time
Current time in ISO 8601 UTC format: 2025-10-18T13:14:27.575Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>ask</slug>
<name>❓ Ask</name>
<model>gpt-5-mini</model>
You have not created a todo list yet. Create one with `update_todo_list` if your task is complicated or involves multiple steps.
</environment_details>

---

**Assistant:**

<attempt_completion>
<result>
**Answer:** The user stack is above the user heap.

- exec allocates the stack at higher addresses by calling uvmalloc(..., sz + (USERSTACK+1)*PGSIZE) and sets sp = sz (stack grows down from that top). See [`kernel/exec.c`](kernel/exec.c:103).
- exec records heap_start = PGROUNDUP(prog_end) and stack_top = sp, so heap_start < stack_top (heap below, stack above). See [`kernel/exec.c`](kernel/exec.c:182).
- vm fault handling treats va >= p->sz as invalid except for the recorded stack region (uses p->stack_top), i.e. the valid stack lives at the high end of the process address space. See [`kernel/vm.c`](kernel/vm.c:551).

</result>
</attempt_completion>

