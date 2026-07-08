#include "hop.h"


static char* removeTilde(char* input)
{   
    char* result = (char*)(calloc(1024, sizeof(char)));

    if(input[0] != '~')
        strcpy(result , input);
    
    else    
        {
        strcpy(result , homedir);    
        strcat(result , input+1); 
        }    
    return result;
}

void hopper(char** argv , int size)  // size is the number of tokens present
{   
    char* cwd = getcwd(NULL , 0);
    
    if(size == 1) // plain hop command
    {
        if (chdir(homedir) != 0) 
        printf("No such directory!\n");
        return;
    }

    for(int i =1 ; i<size;  i++)
    {
        if(strcmp(argv[i] , "-") == 0)
        {   if(prevpwd == NULL)
            {
                printf("OLDPWD not set\n");
                return;
            } 
            else
            {
            cwd = getcwd(NULL , 0);
            chdir(prevpwd);
            prevpwd = cwd;
            }
            
        }
        else if(strcmp(argv[i], ".") == 0 || strcmp(argv[i] , "..")==0)
        {   prevpwd = getcwd(NULL,0);
            chdir(argv[i]);
        
        }
        else
        {   prevpwd = getcwd(NULL,0);
            char* result = removeTilde(argv[i]);
            if(chdir(result) != 0)
            {
                printf("No such directory!\n");
            }
            free(result);
        }
    }

}



