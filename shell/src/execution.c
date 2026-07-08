#include "execution.h"
#include "reveal.h"
#include "activities.h"
#include "utilities.h"
#include "logs.h"

static void run_atomic(AtomicCmd *atom , bool is_backgrounded);
static int run_cmdgroup(CmdGroup* command , bool redirected);
static bool is_builtin(const char* cmd);
static int execute_builtin(AtomicCmd* atom);

static int actual_stdin = -100; 
static int actual_stdout = -100;

static bool is_builtin(const char* cmd)
{
    return (strcmp(cmd, "hop") == 0 || strcmp(cmd, "reveal") == 0 ||
        strcmp("activities" ,cmd) == 0 || strcmp("ping", cmd) == 0 || strcmp("fg",cmd) == 0 || strcmp("bg",cmd) == 0 || strcmp("log", cmd) == 0);
}
static int execute_builtin(AtomicCmd* atom)
{
    if (strcmp(atom->argv[0], "hop") == 0) {
        hopper(atom->argv, atom->argc);
    } else if (strcmp(atom->argv[0], "reveal") == 0) {
        reveal(atom->argv, atom->argc);
    }
    else if(strcmp(atom->argv[0], "activities") == 0)
    {
        activities();
    }
    else if (strcmp(atom->argv[0], "ping") == 0)
    {
        // ... existing ping logic ...
        if(atom->argc<3)
        {
            printf("less number of arguements");
            return -1;
        }
        int sigpid = atoi((atom->argv)[1]) ;int sig = atoi((atom->argv)[2]);
        if(sigpid <=0 || sig<=0)
        {
            printf("Invalid arguements");
            return 0;
        }
        ping_process(sigpid , sig);
    }
    else if (strcmp(atom->argv[0], "log") == 0)
    {
        if (atom->argc == 1) {
            logs_print();
            return 0;
        } else if (atom->argc == 2 && strcmp(atom->argv[1], "purge") == 0) {
            logs_purge();
            return 0;
        } else if (atom->argc == 3 && strcmp(atom->argv[1], "execute") == 0) {
            int idx = atoi(atom->argv[2]);
            if (idx <= 0 || idx > logs_count()) {
                printf("Invalid index\n");
                return -1;
            }
            const char* cmd = logs_get_by_newest_index(idx);
            if (!cmd) {
                printf("Invalid index\n");
                return -1;
            }
            int num_tokens = 3;
            Token *tokens = tokenize_line((char*)cmd, &num_tokens);
            if (tokens == NULL) {
                printf("Failed to parse stored command\n");
                return -1;
            }
            AST *a = parse(tokens);
            if (a != NULL) {
                ShellCmd *c = a->head;
                if (a->is_background) c->separator = SEP_BACKGROUND;
                /* Execute stored command without recording it in history */
                run_code(c);
            }
            free_tokens(tokens, num_tokens);
            return 0;
        } else {
            printf("Usage: log [purge|execute <index>]\n");
            return -1;
        }
    }
    else if(strcmp("fg" , atom->argv[0]) == 0)
    {
        // --- FG Implementation ---
        if (atom->argc < 2) {
            fprintf(stderr, "fg: usage: fg <job_id>\n");
            return -1;
        }

        int job_tocheck = atoi(atom->argv[1]);
        processList* job = head;
        while(job) {
            if(job->job_num == job_tocheck) break;
            job = job->next;
        }

        if (job == NULL) {
            printf("No such job\n");
            return -1;
        }

        pid_t job_pgid = job->group_pid;

        // Print command name being brought to foreground
        printf("%s\n", job->cmdname);

        // 1. Give terminal control to the job's process group
        if (tcsetpgrp(STDIN_FILENO, job_pgid) == -1) {
            perror("fg: tcsetpgrp failed");
            return -1;
        }

        // 2. Send continue signal to resume the job's process group if stopped
        if (kill(-job_pgid, SIGCONT) < 0) {
            perror("fg: kill (SIGCONT) failed");
        }

        // 3. Set global foreground PID tracker for signal handlers (Ctrl+C/Z)
        curr_fg_pid = job_pgid;

        // 4. Wait for the job to change state (terminate or stop again)
        int status;
        if (waitpid(job_pgid, &status, WUNTRACED) == -1) {
            perror("fg: waitpid failed");
            tcsetpgrp(STDIN_FILENO, shell_pgid);
            curr_fg_pid = 0;
            return -1;
        }

        // 5. Restore terminal control to the shell
        tcsetpgrp(STDIN_FILENO, shell_pgid);
        curr_fg_pid = 0;

        // 6. Update job status based on waitpid result
        if (WIFSTOPPED(status)) {
            printf("\nStopped: %s\n", job->cmdname);
            setProcessStatus(job_pgid, 2); // Mark as stopped again (status=2)
        } else {
            removeProcess(job_pgid);
        }
    }
    else if(strcmp("bg" , atom->argv[0]) == 0)
    {
        // --- BG Implementation ---
        if (atom->argc < 2) {
            fprintf(stderr, "bg: usage: bg <job_id>\n");
            return -1;
        }

        int job_tocheck = atoi(atom->argv[1]);
        processList* job = head;
        while(job) {
            if(job->job_num == job_tocheck) break;
            job = job->next;
        }

        if (job == NULL) {
            printf("No such job\n");
            return -1;
        } 
        printf("[%d] %s &\n", job_tocheck , job->cmdname);
        // Check if job status indicates it is stopped (assuming status 2 means stopped)
        if (job->status != 2) {
            printf("Job already running\n");
            return 0; // No action needed if already running
        }

        // Send continue signal to resume the job's process group in the background
        if (kill(-job->group_pid, SIGCONT) < 0) {
            perror("bg: kill (SIGCONT) failed");
            return -1;
        }

        // Update internal status from stopped (2) to running (0)
        setProcessStatus(job->group_pid, 0);
        // --- End of BG Implementation ---
    }
    return 0;
}

void run_code(ShellCmd* command)
{   
    curr_fg_pid = 0;

    if(actual_stdin == -100 && actual_stdout == -100)
    {
        actual_stdin = dup(STDIN_FILENO);
        actual_stdout = dup(STDOUT_FILENO);
    }
     int rc; 
    if(command == NULL)
    return ; // do some handling here

    if(command->separator == SEP_BACKGROUND)
    {
        // background job: fork once then run command group inside child; do not wait
        job_number++;
        rc = fork();
        if (rc > 0) {
            // parent: assign its own pgid (child's pid) and do not tcsetpgrp
            setpgid(rc, rc);
            char fullcmd[4096] = {0};
            /* Build a command string for the whole pipeline: "cmd1 args | cmd2 args | ..." */
            CmdGroup *cg = command->group;
            bool first = true;
            while (cg) {
                AtomicCmd *a = cg->atomic;
                if (!a || a->argc <= 0) { cg = cg->next_in_pipe; continue; }
                if (!first) strcat(fullcmd, " | ");
                first = false;
                for (int j = 0; j < a->argc; ++j) {
                    if (j > 0) strcat(fullcmd, " ");
                    strcat(fullcmd, a->argv[j]);
                }
                cg = cg->next_in_pipe;
            }
            addProcess(fullcmd, rc, job_number);
            printf("[%d] %d\n", job_number, rc);
            command = command->next;
            run_code(command);
        } else if (rc == 0) {
            // child: become its own process group leader and run the group
            setpgid(0, 0);
            int status = run_cmdgroup(command->group, true);
            exit(status != 0 ? 1 : 0);
        } else {
            perror("fork");
        }
    } 
    else
    {
        // If a Ctrl-C was received between commands, abort the remaining ';' sequence
        if (abort_sequence) {
            abort_sequence = 0;
            return;
        }
        // foreground job or sequence: run command group in foreground controlling terminal
        run_cmdgroup(command->group , false);
        // If the foreground job was interrupted by Ctrl-C, abort the remaining ';' sequence
        if (abort_sequence) {
            abort_sequence = 0;
            return;
        }
        command = command->next;
        run_code(command);
    }
} 

static int run_cmdgroup(CmdGroup* command, bool backgrounded)
{
    if (command == NULL)
        return 0;

    // Single command path (no pipeline)
    if (!command->next_in_pipe) {
        if (is_builtin(command->atomic->argv[0])) {
            // Builtins run in shell directly (never interrupted), ignore background flag
            run_atomic(command->atomic, true);
            return 0;
        }
        // External single command
        run_atomic(command->atomic , backgrounded );
        return 0;
    }
    int rc;
    int current_pipe[2] = {-1, -1};
    int prev_pipe = -1;
    int num_pipes = 0;
    CmdGroup* temp = command;
    while (temp->next_in_pipe) {
        temp = temp->next_in_pipe;
        num_pipes++;
    } 
    
    int pids[num_pipes + 1];
    CmdGroup* head = command; // Keep a pointer to the start of the pipeline

    pid_t pgid = 0; // pipeline's process group id
    for (int i = 0; i < num_pipes + 1; i++) {
        if (i < num_pipes) {
            if (pipe(current_pipe) == -1) {
                perror("pipe");
                return -1;
            }
        }

        rc = fork();
        if (rc == -1) {
            perror("fork");
            return -1;
        }

        if (rc == 0) {
            // child sets its process group
            if (pgid == 0) {
                setpgid(0,0);
            } else {
                setpgid(0, pgid);
            }
            // Child Process Logic
            if (prev_pipe != -1) {
                dup2(prev_pipe, STDIN_FILENO);
                close(prev_pipe);
            }
            if (current_pipe[1] != -1) {
                dup2(current_pipe[1], STDOUT_FILENO);
                close(current_pipe[1]);
            }
            if (current_pipe[0] != -1) {
                close(current_pipe[0]);
            }

            // --- Logic from run_atomic is now here ---
            AtomicCmd* atom = head->atomic;
            int inpfd = -1;
                /* ensure child responds to Ctrl-Z (default handler) */
                signal(SIGTSTP, SIG_DFL);
            int fd = -1;

            if (atom->input_file) {
                inpfd = open(atom->input_file, O_RDONLY);
                if (inpfd == -1) {
                    perror("open");
                    exit(1);
                }
                dup2(inpfd, STDIN_FILENO);
                close(inpfd);
            }

            if (atom->output_file) {
                int flags = O_WRONLY | O_CREAT | (atom->is_append ? O_APPEND : O_TRUNC);
                fd = open(atom->output_file, flags, 0644);
                if (fd == -1) {
                    perror("open");
                    exit(1);
                }
                dup2(fd, STDOUT_FILENO);
                close(fd);
            }

            if (is_builtin(atom->argv[0])) {
                // Builtin inside pipeline: just run it here
                execute_builtin(atom);
                exit(0);
            } else {
                if (atom->argc > 0) {
                    execvp(atom->argv[0], atom->argv);
                    fprintf(stderr, "Command not found!\n");
                }
                _exit(127);
            }
        }

        pids[i] = rc;
        // parent sets/records process group
        if (i == 0) {
            pgid = rc;
            setpgid(rc, pgid);
            if (!backgrounded) {
                // give terminal to pipeline
                tcsetpgrp(STDIN_FILENO, pgid);
                curr_fg_pid = pgid; // store group leader
                /* If SIGINT was pressed during setup, deliver it now to the new FG group */
                if (abort_sequence) {
                    kill(-pgid, SIGINT);
                }
            }
        } else {
            setpgid(rc, pgid);
        }
        


        if (prev_pipe != -1) {
            close(prev_pipe);
        }
        if (current_pipe[1] != -1) {
            close(current_pipe[1]);
        }
        prev_pipe = current_pipe[0];
        
        if (i < num_pipes) { // Use head to move through the list
             head = head->next_in_pipe;
        }
    }

    if (prev_pipe != -1) {
        close(prev_pipe);
    }

    int pipeline_status = 0;
    for (int i = 0; i < num_pipes + 1; i++) {
        int status;
        pid_t w = waitpid(pids[i], &status, WUNTRACED);
        if (w <= 0) continue;
        if (WIFSIGNALED(status) && WTERMSIG(status) == SIGINT) {
            abort_sequence = 1;
        } else if (WIFEXITED(status) && WEXITSTATUS(status) == 128 + SIGINT) {
            /* Some programs exit with 128+SIG on Ctrl-C (e.g., 130) */
            abort_sequence = 1;
        }
        if (WIFEXITED(status) && WEXITSTATUS(status) != 0) {
            pipeline_status = -1;
        } else if (WIFSTOPPED(status)) {
            /* pipeline stopped via Ctrl-Z: add job and return to prompt */
            extern pid_t shell_pgid;
            tcsetpgrp(STDIN_FILENO, shell_pgid);
            curr_fg_pid = 0;
            /* Build a command string representing the entire pipeline */
            char fullcmd[4096] = {0};
            CmdGroup *cg = command;
            bool first_cmd = true;
            while (cg) {
                AtomicCmd *a = cg->atomic;
                if (a && a->argc > 0) {
                    if (!first_cmd) strcat(fullcmd, " | ");
                    first_cmd = false;
                    for (int j = 0; j < a->argc; ++j) {
                        if (j > 0) strcat(fullcmd, " ");
                        strcat(fullcmd, a->argv[j]);
                    }
                }
                cg = cg->next_in_pipe;
            }
            addProcess(fullcmd, (int)pgid, ++job_number);
            printf("\nStopped: %d\n", (int)pgid);
            return 0;
        }
    }
    // restore terminal to shell after foreground pipeline completes
    extern pid_t shell_pgid;
    tcsetpgrp(STDIN_FILENO, shell_pgid);
    curr_fg_pid = 0;
    return pipeline_status;
}
static void run_atomic(AtomicCmd* atom, bool is_background)
{   
    int saved_stdout = dup(STDOUT_FILENO);
    int saved_stdin = dup(STDIN_FILENO);
    int inpfd = -1;
    int fd = -1;

    if( atom->input_file ) {
        if (access(atom->input_file, F_OK) != 0) {
            //fprintf(stderr, "No such file: %s\n", atom->input_file);
            printf("No such file or directory!\n");
            goto restore;
        }
        inpfd = open(atom->input_file, O_RDONLY);
        if (inpfd == -1) { perror("open input"); goto restore; }
        dup2(inpfd , STDIN_FILENO);
    }
    if(atom->output_file) {   
        int flags = O_WRONLY | O_CREAT | (atom->is_append ? O_APPEND : O_TRUNC);
        fd = open(atom->output_file, flags, 0644);
        if (fd == -1) { 
            printf("Unable to create file for writing\n"); goto restore; }
        dup2(fd, STDOUT_FILENO);
    }

    if(is_builtin(atom->argv[0])) { execute_builtin(atom); goto restore; }
    if (atom->argc <= 0 || atom->argv == NULL) { goto restore; }

    if (is_background) {
        // Already in background wrapper child: just exec without another fork
        setpgid(0,0);
        signal(SIGINT, SIG_IGN); // ignore Ctrl+C in background
        execvp(atom->argv[0], atom->argv);
        fprintf(stderr, "Command not found!\n");
        _exit(127);
    } else {
        pid_t rc = fork();
        if (rc == 0) {
            setpgid(0,0);
            /* child: restore default for SIGINT and SIGTSTP */
            signal(SIGINT, SIG_DFL);
            signal(SIGTSTP, SIG_DFL);
            execvp(atom->argv[0], atom->argv);
            fprintf(stderr, "Command not found!\n");
            _exit(127);
        } else if (rc > 0) {
            setpgid(rc, rc);
            curr_fg_pid = rc;
            if (tcsetpgrp(STDIN_FILENO, rc) == -1) { /* ignore */ }
            /* If SIGINT was pressed during setup, deliver it now to the new FG proc group */
            if (abort_sequence) {
                kill(-rc, SIGINT);
            }
            /* wait and allow detection of stopped by WIFSTOPPED */
            int status;
            pid_t w = waitpid(rc, &status, WUNTRACED);
            if (w > 0 && WIFSIGNALED(status) && WTERMSIG(status) == SIGINT) {
                abort_sequence = 1;
            } else if (w > 0 && WIFEXITED(status) && WEXITSTATUS(status) == 128 + SIGINT) {
                /* Programs like coreutils sleep may exit with status 130 on Ctrl-C */
                abort_sequence = 1;
            }
            if (w > 0 && WIFSTOPPED(status)) {
                extern pid_t shell_pgid;
                tcsetpgrp(STDIN_FILENO, shell_pgid);
                curr_fg_pid = 0;
                addProcess(atom->argv[0], rc , ++job_number);
                setProcessStatus(rc, 2); /* 2 == stopped */
                printf("\n %d Stopped: %s\n",job_number, atom->argv[0]);
                goto restore;
            }
            extern pid_t shell_pgid; tcsetpgrp(STDIN_FILENO, shell_pgid);
            curr_fg_pid = 0;
        } else {
            perror("fork");
        }
    }

restore:
    if (inpfd != -1) close(inpfd);
    if (fd != -1) close(fd);
    dup2(saved_stdin , STDIN_FILENO);
    dup2(saved_stdout , STDOUT_FILENO);
    close(saved_stdin);
    close(saved_stdout);
}  