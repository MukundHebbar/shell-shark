#ifndef TREEMAKE_H
#define TREEMAKE_H
#include "libraries.h"
#include "tokenizer.h"

/* Separator for a parsed CmdUnit */
typedef enum { SEP_NONE = 0, SEP_SEMICOLON = ';', SEP_BACKGROUND = '&' } Separator;

typedef struct {
    TokenType type;   /* TOKEN_REDIRECT_IN, TOKEN_REDIRECT_OUT, TOKEN_APPEND */
    char *target;     /* filename (malloc'ed) */
} Redirect;

typedef struct {
    char *name;       /* command name - hop reveal or log */
    char **associated;      /* flags and stuff */
    int argc; // length of associated                
    char* filename;
    int mode; // 0 for output from command(>), 1 for input from file(<) and 2 for >> and -1 for no redirection
} Atomic;

typedef struct {
    Atomic *atoms; /* pipeline stages */
    int n_atoms;
} CmdGroup;

typedef struct {
    CmdGroup group;
    Separator sep; /* separator after this group (SEP_NONE if none) 
    tells whether to run it in background or no  
    we will have only one command within this*/
} CmdUnit;

typedef struct {
    CmdUnit *units;
    int n_units;
} ParseResult;

/* Parse tokens according to grammar:
   shell_cmd  ->  cmd_group ((& | ;) cmd_group)* &?
   cmd_group ->  atomic (\| atomic)*
   atomic -> name (name | input | output)*
   input -> < name
   output -> > name | >> name

   On success returns 0 and sets *out to an allocated ParseResult.
   On syntax error prints "Invalid syntax\n", returns -1 and *out is left NULL.
   free_parse_result must be used to free the ParseResult.
*/
//int cfg_parse(const Token *tokens, ParseResult **out);

ParseResult* parse_shell_cmd(Token* tokens);

void free_parse_result(ParseResult *r); 

#endif // PARSER_H