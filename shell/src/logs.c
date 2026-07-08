#include "logs.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define LOGFILE_NAME ".logsfile"
#define MAX_LOGS 15

static char *logs[MAX_LOGS];
static int logs_len = 0;

/* Free all stored log strings and reset */
static void free_all_logs(void) {
    for (int i = 0; i < logs_len; ++i) {
        free(logs[i]);
        logs[i] = NULL;
    }
    logs_len = 0;
}

/* Load logs from LOGFILE_NAME into memory (oldest->newest) */
void logs_init(void) {
    free_all_logs();
    FILE *f = fopen(LOGFILE_NAME, "r");
    if (!f) return;
    char *line = NULL;
    size_t sz = 0;
    ssize_t r;
    while ((r = getline(&line, &sz, f)) != -1 && logs_len < MAX_LOGS) {
        /* Trim trailing newline(s) */
        while (r > 0 && (line[r-1] == '\n' || line[r-1] == '\r')) {
            line[--r] = '\0';
        }
        logs[logs_len] = strdup(line);
        if (!logs[logs_len]) break;
        logs_len++;
    }
    free(line);
    fclose(f);
}

/* Persist current logs (oldest->newest) to LOGFILE_NAME */
void logs_save(void) {
    FILE *f = fopen(LOGFILE_NAME, "w");
    if (!f) return; /* best-effort */
    for (int i = 0; i < logs_len; ++i) {
        fprintf(f, "%s\n", logs[i]);
    }
    fclose(f);
}

/* Return number of stored logs */
int logs_count(void) {
    return logs_len;
}

/* Return pointer to command by newest-index (1 => newest). Caller must not free. */
const char* logs_get_by_newest_index(int index) {
    if (index <= 0 || index > logs_len) return NULL;
    int pos = logs_len - index; /* newest is at logs_len-1 */
    return logs[pos];
}

/* Print stored commands oldest->newest */
void logs_print(void) {
    for (int i = 0; i < logs_len; ++i) {
        printf("%d: %s\n", i+1, logs[i]);
    }
}

/* Remove backing file and clear memory */
void logs_purge(void) {
    free_all_logs();
    unlink(LOGFILE_NAME); /* ignore errors */
}

/* Helper: detect if AST contains atomic command named "log" anywhere.
   Returns true if any atomic argv[0] equals "log". */
static bool ast_contains_log(AST *ast) {
    if (!ast) return false;
    ShellCmd *sc = ast->head;
    while (sc) {
        CmdGroup *cg = sc->group;
        while (cg) {
            AtomicCmd *a = cg->atomic;
            if (a && a->argc > 0 && a->argv && a->argv[0]) {
                if (strcmp(a->argv[0], "log") == 0) return true;
            }
            cg = cg->next_in_pipe;
        }
        sc = sc->next;
    }
    return false;
}

/* Add a new log line preserving oldest->newest order and capacity.
   Do not add duplicates equal to the current newest.
*/
static void add_log_line(const char *cmdline) {
    if (!cmdline) return;
    /* Skip if identical to newest */
    if (logs_len > 0 && strcmp(logs[logs_len-1], cmdline) == 0) return;
    /* If full, drop oldest by shifting */
    if (logs_len == MAX_LOGS) {
        free(logs[0]);
        for (int i = 1; i < MAX_LOGS; ++i) logs[i-1] = logs[i];
        logs_len = MAX_LOGS - 1;
    }
    logs[logs_len] = strdup(cmdline ? cmdline : "");
    if (logs[logs_len]) logs_len++;
}

/* Attempt to add command to logs following rules:
 *  - skip if AST contains any atomic command named "log"
 *  - skip if identical to previous stored command
 *  - store entire cmdline (string) as provided
 */
void logs_try_add(const char *cmdline, AST *ast) {
    if (!cmdline) return;
    if (ast_contains_log(ast)) return;
    add_log_line(cmdline);
}

/* end of file */