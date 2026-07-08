#include "reveal.h"
#include "utilities.h"

static int cmp_strings(const void *a, const void *b) {
    const char *const *sa = a;
    const char *const *sb = b;
    return strcmp(*sa, *sb);
}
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

static int flags(char* str , int* flaga , int* flagl)
{
       // 1 - L , 2 - a , 3 - both , -1 rubbish
       char letter = str[1];
       int i =1;
       
       while(letter != 0)
       {
        if(letter == 'a')
        *flaga = 1;

        else if(letter == 'l')
        *flagl = 1;
        
        else 
        return -1;
        
        letter = str[++i];
       }       
       if(*flaga == 1 && *flagl == 0)
       return 2;

       if( *flaga == 0 && *flagl==1)
       return 1;

       return 3;
}

void reveal(char** argv , int size)
{
    char* checkdir =".";
     int mode = 0; 
    int flaga =0; int flagl =0;
    for(int i = 1 ; i<size ; i++)
    {
       
       if(mode == -1)
       break;

       if(argv[i][0] == '-')
       mode = flags(argv[i] , &flaga , &flagl);

       else if( i == size-1 && argv[i][0] != '-')   // inspect this carefully once
       { 
        
        checkdir = removeTilde(argv[i]);
       }
       else
       {
        printf("No such directory!\n");
       exit(1);
       }
    }
    
    if(strcmp("-" , argv[size-1]) == 0)
    {
        if(prevpwd == NULL)
        {
            printf("No such directory!\n");
            return ;
        } 
        checkdir = strdup(prevpwd);
    }
    int contents = 0 ;
   
        
    
    DIR *dir = opendir(checkdir); 
    if(dir == NULL)
    {   
        printf("No such directory!\n");
        fflush(stdout);
        return;
    }
    struct dirent *entry;
    entry = readdir(dir);

    while(entry != NULL)
    {
        contents++;
        entry = readdir(dir);
    } 
    closedir(dir);
    dir = opendir(checkdir);
    // now we have the number of contents in the location
    char** files = (char**)(malloc(contents*sizeof(char*)));
    for(int i = 0; i < contents; i++)
    {
        entry = readdir(dir);
       files[i] = strdup(entry->d_name);
    }
    closedir(dir);
    qsort(files, contents, sizeof(char*), cmp_strings);

    if(mode == -1)
    {
        printf("Invalid flags\n"); 
        exit(1);
        return;
    }
    for(int i =0 ; i<contents ; i++)
    {   if(flagl == 1)
        {if(flaga == 1 || files[i][0] != '.')
        printf("%s\n",files[i]);
        }
            
        else if(flagl != 1)
        if(flaga == 1 || files[i][0] != '.')
        printf("%s ",files[i]);
    }
    if(flagl != 1)
    printf("\n");

    

}