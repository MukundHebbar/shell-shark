
#ifndef PARSER2_H
#define PARSER2_H

#include "tokenizer.h"
 

// Corresponds to the 'atomic' rule
typedef struct AtomicCmd {
    int argc;
    char **argv; // Command name and its arguments
    char *input_file;
    char *output_file;
    int is_append; // Flag for '>>'
} AtomicCmd;

// Corresponds to the 'cmd_group' rule (a pipeline)
typedef struct CmdGroup {
    AtomicCmd *atomic;
    struct CmdGroup *next_in_pipe; // The next command in a pipeline (after |)
        // i have given up and decided to use linked lists rather than arrays to maintain the tree structure
} CmdGroup;

// Represents the connection between cmd_groups
typedef enum {
    SEP_NONE,       // No separator, end of command
    SEP_SEMICOLON,  // Separator is ;
    SEP_BACKGROUND  // Separator is &
} Separator;

// Corresponds to the 'shell_cmd' rule
typedef struct ShellCmd {
    CmdGroup *group;
    Separator separator;   // The separator that FOLLOWS this command
    struct ShellCmd *next; // Next command group after the separator 
    // i have given up and decided to use linked lists rather than arrays to maintain the tree structure
} ShellCmd;

// A wrapper for the entire parsed command line
typedef struct {
    ShellCmd *head;
    int is_background; // True if the entire line ends with an '&' pushing it to the background
} AST;

// each shell cmd type/node represents a segment separated by rest of the input by user using & or ; separators

AST* parse(Token *input_tokens) ;
extern int flag;
#endif

