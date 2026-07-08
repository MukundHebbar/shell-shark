#ifndef TOKENIZER_H

#define TOKENIZER_H

#include "libraries.h"
#include "utilities.h"

typedef enum {
    TOKEN_NAME,   
    TOKEN_PIPE,     // for | piping
    TOKEN_REDIRECT_OUT,   // >
    TOKEN_REDIRECT_IN,    // <
    TOKEN_APPEND,  // this is for >> append operation
    TOKEN_SEMICOLON,      // ;
    TOKEN_AND,            // && anyway these are not implemented
    TOKEN_OR,             // || anyway these are not implemented
    TOKEN_BACKGROUND,   // for single &
    TOKEN_NEWLINE,
    TOKEN_EOF
} TokenType;


typedef struct {
    TokenType type;
    char *text; // only set for TOKEN_NAME (malloc'ed), otherwise NULL
} Token;

Token *tokenize_line(const char *line, int *out_count);

/** Free tokens returned by tokenize_line */
void free_tokens(Token *tokens, int count); // to avoid any sort of memory leak during the tokenisation process

#endif