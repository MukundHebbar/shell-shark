#include "tokenizer.h"

/* Simple dynamic array append */
static void append_token(Token **arr, int *cnt, int *cap, Token t) {
    if (*cnt >= *cap) {
        int newcap = (*cap == 0) ? 16 : (*cap * 2);
        Token *n = realloc(*arr, newcap * sizeof(Token));
        if (!n) {
            perror("realloc");
            exit(1);
        }
        *arr = n;
        *cap = newcap;
    }
    (*arr)[(*cnt)++] = t; 
}

/* Tokenize: names are split on whitespace (like a normal shell).
   Operators: |, &, >, >>, <, ; are separate tokens.
   NOTE: the sequences "&&" and "||" are NOT recognized as logical AND/OR tokens;
   they are returned as NAME tokens with text "&&" or "||".
*/
Token *tokenize_line(const char *line, int *out_count) {
    if (!line) {
        if (out_count) *out_count = 0;
        return NULL;
    }

    Token *tokens = NULL;
    int count = 0, cap = 0;
    size_t i = 0, len = strlen(line);

    while (i < len) {
        /* skip spaces and tabs and carriage returns (but treat newline as token) */
        if (line[i] == ' ' || line[i] == '\t' || line[i] == '\r') {
            i++;
            continue;
        }

        if (line[i] == '\n') {
            Token t = { .type = TOKEN_NEWLINE, .text = NULL };
            append_token(&tokens, &count, &cap, t);
            i++;
            continue;
        }

        char c = line[i];

        /* & : single & is background, "&&" should be treated as a NAME token "&&" */
        if (c == '&') {
            if (i + 1 < len && line[i+1] == '&') {
                char *txt = malloc(3);
                if (!txt) { perror("malloc"); exit(1); }
                txt[0] = '&'; txt[1] = '&'; txt[2] = '\0';
                Token t = { .type = TOKEN_NAME, .text = txt };
                append_token(&tokens, &count, &cap, t);
                i += 2;
            } else {
                Token t = { .type = TOKEN_BACKGROUND, .text = NULL };
                append_token(&tokens, &count, &cap, t);
                i += 1;
            }
            continue;
        }

        /* | : single | is PIPE, "||" should be treated as a NAME token "||" */
        if (c == '|') {
            if (i + 1 < len && line[i+1] == '|') {
                char *txt = malloc(3);
                if (!txt) { perror("malloc"); exit(1); }
                txt[0] = '|'; txt[1] = '|'; txt[2] = '\0';
                Token t = { .type = TOKEN_NAME, .text = txt };
                append_token(&tokens, &count, &cap, t);
                i += 2;
            } else {
                Token t = { .type = TOKEN_PIPE, .text = NULL };
                append_token(&tokens, &count, &cap, t);
                i += 1;
            }
            continue;
        }

        /* > and >> */
        if (c == '>') {
            if (i + 1 < len && line[i+1] == '>') {
                Token t = { .type = TOKEN_APPEND, .text = NULL };
                append_token(&tokens, &count, &cap, t);
                i += 2;
            } else {
                Token t = { .type = TOKEN_REDIRECT_OUT, .text = NULL };
                append_token(&tokens, &count, &cap, t);
                i += 1;
            }
            continue;
        }

        /* < */
        if (c == '<') {
            Token t = { .type = TOKEN_REDIRECT_IN, .text = NULL };
            append_token(&tokens, &count, &cap, t);
            i += 1;
            continue;
        }

        /* ; */
        if (c == ';') {
            Token t = { .type = TOKEN_SEMICOLON, .text = NULL };
            append_token(&tokens, &count, &cap, t);
            i += 1;
            continue;
        }

        /* NAME: split on whitespace and operator chars (| & < > ;) */
        size_t start = i;
        while (i < len) {
            char nc = line[i];
            if (nc == ' ' || nc == '\t' || nc == '\r' || nc == '\n') break;
            if (nc == '|' || nc == '&' || nc == '<' || nc == '>' || nc == ';') break;
            i++;
        }
        size_t slen = i - start;
        if (slen > 0) {
            char *txt = malloc(slen + 1);
            if (!txt) { perror("malloc"); exit(1); }
            memcpy(txt, line + start, slen);
            txt[slen] = '\0';
            Token t = { .type = TOKEN_NAME, .text = txt };
            append_token(&tokens, &count, &cap, t);
        }
    }

    /* EOF token */
    Token eof = { .type = TOKEN_EOF, .text = NULL };
    append_token(&tokens, &count, &cap, eof);

    if (out_count) *out_count = count;
    return tokens;
}

void free_tokens(Token *tokens, int count) {
    if (!tokens) return;
    for (int i = 0; i < count; ++i) {
        free(tokens[i].text);
    }
    free(tokens);
}