#include "parser.h"


static bool parse_shell_cmd(Token *tokens, int *pos);
static bool parse_cmd_group(Token *tokens, int *pos);
static bool parse_atomic(Token *tokens, int *pos);

static bool expect(Token *tokens, int *pos, TokenType type) {
    if (tokens[*pos].type == type) {
        (*pos)++;
        return true;
    }
    return false;
}

static bool parse_atomic(Token *tokens, int *pos) {
    // atomic -> NAME (NAME | input | output)*
    if (!expect(tokens, pos, TOKEN_NAME)) return false;

    for (;;) {
        if (tokens[*pos].type == TOKEN_NAME) {
            (*pos)++;
        } else if (tokens[*pos].type == TOKEN_REDIRECT_IN) {
            (*pos)++;
            if (!expect(tokens, pos, TOKEN_NAME)) return false;
        } else if (tokens[*pos].type == TOKEN_REDIRECT_OUT ||
                   tokens[*pos].type == TOKEN_APPEND) {
            (*pos)++;
            if (!expect(tokens, pos, TOKEN_NAME)) return false;
        } else {
            break; // no more args
        }
    }
    return true;
}

static bool parse_cmd_group(Token *tokens, int *pos) {
    // cmd_group -> atomic (| atomic)*
    if (!parse_atomic(tokens, pos)) return false;

    while (tokens[*pos].type == TOKEN_PIPE) {
        (*pos)++;
        if (!parse_atomic(tokens, pos)) return false;
    }
    return true;
}

static bool parse_shell_cmd(Token *tokens, int *pos) {
    // shell_cmd -> cmd_group ((& | ;) cmd_group)* &?
    int save = *pos;
    if (!parse_cmd_group(tokens, pos)) {
        *pos = save;
        return false;
    }

    // Zero or more (& | ;) cmd_group pairs
    for (;;) {
        TokenType tt = tokens[*pos].type;
        if (tt == TOKEN_BACKGROUND || tt == TOKEN_SEMICOLON) {
            // For a pair, we must have another cmd_group after the separator.
            // BUT: if it's '&' and it is the optional trailing '&', we handle it later.
            if (tt == TOKEN_BACKGROUND) {
                // Look ahead: if next is EOF (or NEWLINE treated as end) this '&'
                // can be the optional trailing one, so break and let trailing '&' logic consume it.
                if (tokens[*pos + 1].type == TOKEN_EOF || tokens[*pos + 1].type == TOKEN_NEWLINE) {
                    break; // optional trailing &
                }
            }
            if (tt == TOKEN_SEMICOLON) {
                // Grammar does NOT allow trailing ';', must have a cmd_group after it.
                if (tokens[*pos + 1].type == TOKEN_EOF || tokens[*pos + 1].type == TOKEN_NEWLINE) {
                    return false; // trailing ';' invalid
                }
            }

            (*pos)++; // consume separator
            if (!parse_cmd_group(tokens, pos)) {
                return false;
            }
            continue;
        }
        break;
    }

    // Optional trailing '&'
    if (tokens[*pos].type == TOKEN_BACKGROUND) {
        (*pos)++; // consume trailing &
    }

    // Must end at EOF (or NEWLINE before EOF)
    if (tokens[*pos].type == TOKEN_NEWLINE) {
        (*pos)++;
    }
    if (tokens[*pos].type != TOKEN_EOF) {
        return false;
    }
    return true;
}

bool validate(Token *tokens) {
    int pos = 0;
    if (!parse_shell_cmd(tokens, &pos)) return false;
    return true;
}