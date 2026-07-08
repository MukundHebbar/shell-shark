#ifndef LOGS_H
#define LOGS_H

#include "libraries.h"
#include "utilities.h"
#include "parser2.h"

/* Public logging API
 *
 * - logs_init() loads history from .logsfile (max 15 entries)
 * - logs_save() writes current history to .logsfile
 * - logs_try_add(cmdline, ast) attempts to record a command following rules:
 *     * skip if any atomic command name == "log"
 *     * skip if identical to last stored command
 *     * keep at most 15 entries (circular buffer, oldest->newest)
 * - logs_print() prints stored commands oldest->newest
 * - logs_purge() clears history and removes backing file
 * - logs_get_by_newest_index(i) returns stored command (1-based newest->oldest)
 * - logs_count() returns current count
 */

void logs_init(void);
void logs_save(void);
void logs_try_add(const char *cmdline, AST *ast);
void logs_print(void);
void logs_purge(void);
const char* logs_get_by_newest_index(int index); /* 1-based newest->oldest */
int logs_count(void);

#endif