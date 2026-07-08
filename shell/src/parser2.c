#include "parser2.h"

static Token *tokens;
static int current_token_pos;


// Forward declarations for the recursive parser functions
ShellCmd* parse_shell_cmd();
CmdGroup* parse_cmd_group();
AtomicCmd* parse_atomic();

// Helper function to peek at the current token without consuming it
static Token current_token() {
    return tokens[current_token_pos];
}

// Helper function to advance to the next token
static void advance() {
    // We don't free the text of the previous token because the AST needs it
    current_token_pos++;
}

// Helper to create a new AtomicCmd node
AtomicCmd* create_atomic_cmd() {
    AtomicCmd *cmd = (AtomicCmd*)malloc(sizeof(AtomicCmd));
    cmd->argc = 0;
    // As requested, use a fixed size. We'll set a max of 16 args.
    cmd->argv = (char**)malloc(sizeof(char*) * 16);
    cmd->argv[0] = NULL;
    cmd->input_file = NULL;
    cmd->output_file = NULL;
    cmd->is_append = 0;
    return cmd;
}

/**
 * Parses: atomic -> name (name | input | output)*
 */
AtomicCmd* parse_atomic() {
    if (current_token().type != TOKEN_NAME) {
        if(flag == 0) 
        printf("Invalid Syntax!\n");
         flag = 1;
        return NULL;
    }

    AtomicCmd *cmd = create_atomic_cmd();
    cmd->argv[cmd->argc++] = current_token().text;  // command name
    advance();

    while (1) {
        TokenType type = current_token().type;

        /* Handle redirections BEFORE treating bare NAME as an argument so that
           the filename right after <, >, >> is not swallowed as a normal arg. */
        if (type == TOKEN_REDIRECT_IN) {
            advance(); // consume '<'
            if (current_token().type != TOKEN_NAME) {
                if(flag == 0)
                printf("Invalid Syntax!\n");
                fflush(stdout);
                flag = 1;
                return NULL;
            }
            cmd->input_file = current_token().text;
            advance();
        } else if (type == TOKEN_REDIRECT_OUT) {
            advance(); // consume '>'
            if (current_token().type != TOKEN_NAME) {
                if(flag == 0) 
                printf("Invalid Syntax!\n");
                fflush(stdout);
                flag = 1;
                return NULL;
            }
            cmd->output_file = current_token().text;
            cmd->is_append = 0;
            advance();
        } else if (type == TOKEN_APPEND) {
            advance(); // consume '>>'
            if (current_token().type != TOKEN_NAME) {
                if(flag == 0) 
                printf("Invalid Syntax!\n");
                fflush(stdout);
                flag = 1;
                return NULL;
            }
            cmd->output_file = current_token().text;
            cmd->is_append = 1;
            advance();
        } else if (type == TOKEN_NAME) {
            if (cmd->argc < 15) {
                cmd->argv[cmd->argc++] = current_token().text;
            }
            advance();
        } else {
            break;
        }
    }

    cmd->argv[cmd->argc] = NULL;

    if(strcmp("reveal" , cmd->argv[0]) == 0) 
    {
        int count = 0 ;
        for(int i = 1 ; i<cmd->argc ; i++)
        {
            if(cmd->argv[i][0] != '-' || strcmp(cmd->argv[i], "-") == 0)
            count++;
        }
        if(count > 1)
        { flag = 1; 
            printf("reveal: Invalid Syntax!\n");
            return NULL;}
    } 
    else if(strcmp("ping" , cmd->argv[0]) == 0)
    {
        if(cmd->argc != 3)
        {
            printf("Invalid Syntax!\n");
            flag = 1 ; 
            return NULL;
        } 
        if(!(is_valid_number(cmd->argv[1]) && is_valid_number(cmd->argv[2])))
        {
            printf("Invalid Syntax!\n");
            flag = 1 ; 
            return NULL;
        }
    } 
     else if(strcmp("fg" , cmd->argv[0]) == 0)
     {
        if(cmd->argc != 2 || !is_valid_number(cmd->argv[1]) )
        {
            printf("Invalid Syntax!\n");
            flag =1; return NULL;
        }
     }
    return cmd;
}

/**
 * Parses: cmd_group -> atomic (\| atomic)*
 */
CmdGroup* parse_cmd_group() {
    AtomicCmd *atomic = parse_atomic();
    if (!atomic) {
        return NULL;
    }

    CmdGroup *head = (CmdGroup*)malloc(sizeof(CmdGroup));
    head->atomic = atomic;
    head->next_in_pipe = NULL;

    CmdGroup *current = head;
    while (current_token().type == TOKEN_PIPE) {
        advance(); // Consume '|'
        
        atomic = parse_atomic();
        if (!atomic) {
            if(flag == 0) 
            printf("Invalid Syntax!\n");
                fflush(stdout);
            flag = 1;
            // Free memory for the partially built group
            free(head);
            return NULL;
        }

        CmdGroup *next_node = (CmdGroup*)malloc(sizeof(CmdGroup));
        next_node->atomic = atomic;
        next_node->next_in_pipe = NULL;
        current->next_in_pipe = next_node;
        current = next_node;
    }

    return head;
}


/**
 * Parses: shell_cmd -> cmd_group ((& | ;) cmd_group)* &?
 */
AST* parse(Token *input_tokens) {
    tokens = input_tokens;
    current_token_pos = 0;
    flag = 0; // no problesms
    if (current_token().type == TOKEN_EOF || current_token().type == TOKEN_NEWLINE) {
        return NULL; // Empty input
    }
    
    // Rule check: Cannot start with a semicolon
    if (current_token().type == TOKEN_SEMICOLON) {
        if(flag == 0) 
        printf("Invalid Syntax!\n");
                fflush(stdout);
        flag  = 1;
        return NULL;
    }

    AST *ast = (AST*)malloc(sizeof(AST));
    ast->is_background = 0;

    CmdGroup *group = parse_cmd_group();
    if (!group) return NULL;

    ast->head = (ShellCmd*)malloc(sizeof(ShellCmd));
    ast->head->group = group;
    ast->head->separator = SEP_NONE;
    ast->head->next = NULL;

    ShellCmd *current = ast->head;

    while (current_token().type == TOKEN_SEMICOLON || current_token().type == TOKEN_BACKGROUND) {
        TokenType separator_token = current_token().type;

        // Rule check: No empty commands between semicolons
        if (separator_token == TOKEN_SEMICOLON && tokens[current_token_pos + 1].type == TOKEN_SEMICOLON) {
            if(flag == 0)  
            printf("Invalid Syntax!\n");
                fflush(stdout);
              flag  = 1;
             return NULL;
        }
      
        advance(); // Consume ';' or '&'

        // Rule check: No trailing semicolon
        if (separator_token == TOKEN_SEMICOLON && 
           (current_token().type == TOKEN_EOF || current_token().type == TOKEN_NEWLINE)) {
            if(flag == 0) 
            printf("Invalid Syntax!\n");
                fflush(stdout);
            flag  = 1;
            return NULL;
        }
        
        // If the line ends after a '&', it's a background job, not a separator for a new command.
        if (current_token().type == TOKEN_EOF || current_token().type == TOKEN_NEWLINE) {
            if (separator_token == TOKEN_BACKGROUND) {
                current->separator = SEP_BACKGROUND;
                ast->is_background = 1;
                break; // End of parsing
            } else {
                // This case is already handled by the "trailing ';'" check above, but we keep the logic clear.
                break;
            }
        }

        group = parse_cmd_group();
        if (!group) {
            if(flag == 0)
            printf("Invalid Syntax!\n");
                fflush(stdout);
            flag  = 1;
            return NULL;
        }

        current->separator = (separator_token == TOKEN_SEMICOLON) ? SEP_SEMICOLON : SEP_BACKGROUND;
        current->next = (ShellCmd*)malloc(sizeof(ShellCmd));
        current = current->next;
        current->group = group;
        current->separator = SEP_NONE;
        current->next = NULL;
    }

    // Final check for an optional trailing '&' for the whole line.
    if (current_token().type == TOKEN_BACKGROUND) {
        advance();
        current->separator = SEP_BACKGROUND;
        ast->is_background = 1;
    }
    
    // After parsing, we should be at the end of the input.
    if (current_token().type != TOKEN_EOF && current_token().type != TOKEN_NEWLINE) {
       if(flag == 0)
        printf("Invalid Syntax!\n");
                fflush(stdout);
            flag  = 1;
        // Clean up and fail
        return NULL;
    }

    return ast;
}