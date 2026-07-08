// utilities.h (Assumed content based on your .c files)

#ifndef UTILITIES_H
#define UTILITIES_H

#include "libraries.h" // Assuming this contains stdio.h, stdlib.h, string.h, etc.

// --- Structure Definition ---
typedef struct processList {
    char* cmdname;
    int pid;           // Process ID of the leader a process in the group
    int group_pid;     // Process Group ID (PGID) for job control <--- NEW FIELD
    struct processList* next;
    int status;        // 0=running, 1=done, 2=stopped, -1=error
    int job_num;
} processList;

// --- Global Variables Declaration ---
extern processList* head;
extern char* homedir;
extern char* prevpwd;

// --- Function Prototypes ---
char* addTilde(char* currentdir, char *addhomedir);
void addProcess(char* cmdname, int pid, int jobnum);
void removeProcess(int pid_to_remove); // <--- NEW PROTOTYPE
void checkProcess();
void printAllthings();
void setProcessStatus(int pid, int status);
bool is_valid_number(const char *str);

#endif // UTILITIES_H