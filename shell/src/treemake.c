#include "treemake.h"


// lets put some function declarations heree
// hee hee

static CmdUnit parse_cmd_group(int start , int end , Token *tokens , bool isBackground) ; // start and end are separator exclusive only
// the user's input will never start with a ; token
static Atomic parse_redirect(int begin , int end , Token* tokens ) ;

static CmdGroup parse_atomic_cmd(int start, int end, Token* tokens);

 ParseResult* parse_shell_cmd(Token* tokens) // our strategy here is to first construct children based on &,; separators

{
    int total_tokens = 0;
    while (tokens[total_tokens].type != TOKEN_EOF) 
    {
        total_tokens++;
    } 
    if(total_tokens == 0)
    {
        printf("\n");
        return NULL ;
    }
    ParseResult* result = (ParseResult*)(malloc(sizeof(ParseResult)));
    if(!result)
    {
        perror("Unable to malloc\n");
        return NULL;
    }

    int n_units = 1; // At least one unit
    for (int i = 0; i < total_tokens; i++) {
        if (tokens[i].type == TOKEN_SEMICOLON || tokens[i].type == TOKEN_BACKGROUND) {
            // Only count as separator if it's not the last token (trailing & case)
            if (i < total_tokens - 1) {
                n_units++;
            }
        }
    } 

    result->units = malloc(n_units * sizeof(CmdUnit));
    result->n_units = n_units;

    int start = 0;
    int unit_idx = 0;
    int separator_found = 0 ;//0 is false
    for(int i = 0; i <= total_tokens ; i++)
    {   Separator sep ; 
        separator_found = 0;
        
        if(i == total_tokens)
        {separator_found = 1;
            sep = SEP_SEMICOLON;
        }
        else if(tokens[i].type == TOKEN_SEMICOLON)
        {
            sep = SEP_SEMICOLON;
            separator_found = 1 ;
            if(i == 0) // just in case user gives ; at the beginning, which is actually not allowed
            {
                start = 1; 
                continue; 
            }
        }
        else if(tokens[i].type == TOKEN_BACKGROUND)
        {
            sep = SEP_BACKGROUND;
            separator_found = 1;
        } 
        else 
        separator_found = 0;

        if(separator_found == 1 && sep == SEP_SEMICOLON) // we found a separator - ;
        {
            result->units[ unit_idx ] = parse_cmd_group(start , i-1 , tokens , false); // false - not a background process
            result->units[unit_idx].sep = SEP_SEMICOLON;
            start = i+1 ; 
            n_units++;
            unit_idx++;
        } 
        else if( separator_found == 1 && sep == SEP_BACKGROUND )
        {
            result->units[ unit_idx ] = parse_cmd_group(start , i-1 , tokens , true ); // false - not a background process
            result->units[unit_idx].sep = SEP_BACKGROUND;
            start = i+1 ; // update operation
            
            unit_idx++; // update operation   
        }

    } 
        

        return result;
}

static  CmdUnit parse_cmd_group(int start, int last , Token* tokens , bool background) 
{
    // if there is a background use a fork and do all that
    
    // here our job is to return a wrapper to a bunch of things split by | 
    
    CmdUnit result;
    result.sep = SEP_SEMICOLON;
    if(background)
    result.sep = SEP_BACKGROUND;
    
    result.group = parse_atomic_cmd(start , last , tokens);
    return result;
} 

static CmdGroup parse_atomic_cmd(int start , int last , Token* tokens)
{
    CmdGroup result ; 
    int n_atomic = 1;

    for(int i = start;  i<=last ; i++)
    {
        if(tokens[i].type == TOKEN_PIPE)
        n_atomic++;

    } 

    result.n_atoms = n_atomic; 
    result.atoms = (Atomic*)(malloc(n_atomic*sizeof(Atomic)));
    int atom_id = 0; 
    int begin = 0 ;
    int pipefound = 0 ; // false - 0
    
    for(int i = start ; i<=last ; i++)
    {
        pipefound = 0 ;

        if(tokens[i].type == TOKEN_PIPE || i == last)
        {   
            // the last atomic statement will not have a pipe deviating from stdout
            // this piping and redirection will be handling in execution
            (result.atoms)[i] = parse_redirect(begin , i-1 , tokens ) ;
            begin = i+1; 
            atom_id++;
        }
       
    } 
    return result;

}

static Atomic parse_redirect(int start , int end , Token* tokens)
{
    

}