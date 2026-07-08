#include "libraries.h"
#include "usrprompt.h"
#include "utilities.h"

extern processList* head ; 

char* UserPrompt(char* currentdir) // this function prompts the user for input and takes it 
{
    char* username = getenv("USER");
    struct utsname sys_info;

    uname(&sys_info);
    printf("<%s@%s:",username , sys_info.nodename); 
    printf("%s",currentdir);
    printf("> ");

    char *command = (char*)(malloc(1024*sizeof(char)));
    if(!command) return NULL;
    if (fgets(command, 1024 , stdin) == NULL) {
        free(command);
        return NULL; // EOF or error
    }
    // remove trailing newline
    size_t len = strlen(command);
    if (len > 0 && command[len-1] == '\n') command[len-1] = '\0';
    return command;
}

