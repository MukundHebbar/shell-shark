#include "activities.h"



void activities()
{
    processList* temp = head;
    processList* prev = NULL;
    int num = 0;
    
    // First, check all processes and update their status
    checkProcess();
    
    // Remove completed processes and print active ones
    while(temp != NULL)
    {
        if(temp->status == 1) // Process completed successfully
        {
            // Remove from list
            if(prev == NULL) // First node
            {
                head = temp->next;
            }
            else
            {
                prev->next = temp->next;
            }
            
            processList* to_delete = temp;
            temp = temp->next;
            
            free(to_delete->cmdname);
            free(to_delete);
        }
        else if(temp->status == -1) // Process terminated with error
        {
            // Remove from list
            if(prev == NULL) // First node
            {
                head = temp->next;
            }
            else
            {
                prev->next = temp->next;
            }
            
            processList* to_delete = temp;
            temp = temp->next;
            
            free(to_delete->cmdname);
            free(to_delete);
        }
        else  // Process still running (status == 0)
        {
            num++;
            if(temp->status == 0)
            printf("%d : %s - Running\n", temp->pid, temp->cmdname);
            
            else if(temp->status == 2)
            printf("%d : %s - Stopped\n", temp->pid, temp->cmdname);

            prev = temp;
            temp = temp->next;
        }
    }
    
    if(num == 0)
    {
       ;// printf("No active background processes\n");
    }
}


void ping_process(pid_t pid, int signal_number) {
    // Calculate actual signal using modulo 32
    int actual_signal = signal_number % 32;
    while (waitpid(-1, NULL, WNOHANG) > 0) {
        // reap any finished children
    }
    // Send the signal to the process
    int result = kill(pid, actual_signal);
    
    if (result == 0) {
        // After sending the signal, check immediately if the process has already terminated.
        int status = 0;
        pid_t w = waitpid(pid, &status, WNOHANG);
        if (w == pid) {
            // Process terminated as a result of signal; remove from job table quietly
            removeProcess(pid);
            // Do not print termination details here (user requested silence)
            // Report that the process was not found on subsequent pings instead.
            printf("Sent signal %d to process with pid %d\n", signal_number, pid);
        } else {
            // Still running
            printf("Sent signal %d to process with pid %d\n", signal_number, pid);
        }
    } else {
        // Check the specific error
        if (errno == ESRCH) {
            printf("No such process found\n");
        } else if (errno == EPERM) {
            printf("Permission denied to send signal to process %d\n", pid);
        } else {
            printf("Error sending signal: %s\n", strerror(errno));
        }
    }
}

void send_to_foreground() 
{
    return;
}