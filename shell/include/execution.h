#ifndef EXECUTION_H
#define EXECUTION_H

#include "libraries.h"
#include "parser2.h"
#include "hop.h"

extern int job_number ;
extern pid_t curr_fg_pid;
extern processList* head ;
extern pid_t shell_pgid; // defined in main.c
extern volatile sig_atomic_t abort_sequence;
extern volatile sig_atomic_t in_sequence;
void run_code(ShellCmd *start);

#endif
 