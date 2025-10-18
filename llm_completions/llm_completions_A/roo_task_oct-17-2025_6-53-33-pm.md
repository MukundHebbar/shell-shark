**User:**

<task>
Now i want implementation of swapping of pages once the memory is full - i.e kalloc cannot find any free pages. 

These are my requirements - 
Swapping (35 Marks)

Specification

    Per-Process Swap Area [8 Marks]
        Each process must have its own swap file in the root directory, named uniquely (e.g., /pgswp00023).
        Created during exec() and deleted on process exit.
        No sharing or reuse between processes.
        Swap file uses regular disk blocks (no dedicated partition required).

Right now i want a reliable, simple and robust way to mainain per process swap file/area on the disk.
</task>
<environment_details>
# VSCode Visible Files
kernel/proc.h

# VSCode Open Tabs
user/ulib.c,kernel/proc.h,kernel/exec.c,kernel/proc.c,kernel/vm.c,kernel/trap.c,user/usertests.c

# Current Time
Current time in ISO 8601 UTC format: 2025-10-17T13:23:33.296Z
User time zone: Asia/Calcutta, UTC+5:30

# Current Cost
$0.00

# Current Mode
<slug>code</slug>
<name>💻 Code</name>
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
user/mkdir.c
user/printf.c
user/rm.c
user/sh.c
user/stressfs.c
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

