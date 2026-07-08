

#include "libraries.h"
#include "utilities.h"

char* addTilde(char* currentdir, char *addhomedir)
{
    int csize = strlen(currentdir);
    int hsize =  strlen(addhomedir);
    char* result  = (char*)(calloc(1024 , sizeof(char)));
    if(hsize>csize)
    {
        strcpy(result , currentdir);
        return result;
    }

    if (strncmp(currentdir, addhomedir, hsize) == 0 && (currentdir[hsize] == '/' || currentdir[hsize] == '\0')) {
        result[0] = '~';
        strcpy(result + 1, currentdir + hsize);
        return result;
    } else {
        strcpy(result, currentdir);
        return result;
    }


    
}

void addProcess(char* cmdname , int pid , int jobnum)
{
    processList* new_process = (processList*)(malloc(sizeof(processList)));
    new_process->cmdname = strdup(cmdname);
    new_process->pid = pid;
    new_process->group_pid = pid; // Store PGID. In this shell, leader PID = PGID.
    new_process->job_num = jobnum;
    new_process->status = 0; // Set initial status to running
    new_process->next = NULL;

    if(head == NULL)
    {
        head = new_process;
    }
    else
    {
        processList* temp = head;
        while(temp->next != NULL) {
            temp = temp->next;
        }
        temp->next = new_process;
    }
}
void removeProcess(int pid_to_remove) {
    processList *temp = head;
    processList *prev = NULL;

    // If head node itself holds the key to be deleted
    if (temp != NULL && temp->pid == pid_to_remove) {
        head = temp->next; // Changed head
        free(temp->cmdname);
        free(temp);        // free old head
        return;
    }

    // Search for the key to be deleted, keep track of the previous node
    while (temp != NULL && temp->pid != pid_to_remove) {
        prev = temp;
        temp = temp->next;
    }

    // If key was not present in linked list
    if (temp == NULL) return;

    // Unlink the node from linked list
    prev->next = temp->next;

    free(temp->cmdname);
    free(temp); // Free memory
}


void checkProcess()
{
    if (head == NULL) return;

    processList *ptr = head;
    processList *next_ptr = NULL; // Need to store next in case ptr is freed

    while (ptr != NULL) {
        next_ptr = ptr->next; // Save next pointer before potential removal

        if(ptr->status == 0) // Only check running processes
        {
            int status = 0;
            pid_t r = waitpid(ptr->pid, &status, WNOHANG);

            if (r == ptr->pid) {
                // Print result and remove from job list
                if (WIFEXITED(status)) {
                    if (WEXITSTATUS(status) == 0) {
                        printf("%s with pid %d exited normally\n", ptr->cmdname, ptr->pid);
                    } else {
                        printf("%s with pid %d exited abnormally\n", ptr->cmdname, ptr->pid);
                    }
                } else if (WIFSIGNALED(status)) {
                    printf("%s with pid %d exited abnormally\n", ptr->cmdname, ptr->pid);
                }
                removeProcess(ptr->pid);
            }
        }
        ptr = next_ptr;
    }
}

void printAllthings()
{
    processList *ptr = head;
    while(ptr != NULL) 
    {
        if (ptr->status == 2) {
            printf("%d : %s - Stopped\n", ptr->pid, ptr->cmdname);
        } else if (ptr->status == 0) {
            printf("%d : %s - Running\n", ptr->pid, ptr->cmdname);
        } else {
            printf("%d : %s - Done\n", ptr->pid, ptr->cmdname);
        }
        ptr = ptr->next;    
    } 
    return ;
}

void setProcessStatus(int pid, int status) {
    processList *p = head;
    while (p) {
        if (p->pid == pid) {
            p->status = status;
            return;
        }
        p = p->next;
    }
}

bool is_valid_number(const char *str) {
    if (!str || *str == '\0') {
        return false;
    }
    
    // Check each character - must be digits only
    for (int i = 0; str[i] != '\0'; i++) {
        if (!isdigit(str[i])) {
            return false;
        }
    }
    
    return true;
}
