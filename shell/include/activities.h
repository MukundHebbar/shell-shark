#ifndef ACTIVITIES_H

#define ACTIVITIES_H
#include "libraries.h"
#include "utilities.h"

extern int job_number ;
// we already have process api's here

void activities() ;
void ping_process(pid_t pid, int signal_number);
void setProcessStatus(int pid, int status);
void send_to_foreground();
void send_to_background();

#endif 

