#include "libraries.h"
#include "usrprompt.h"
#include "utilities.h"
#include "parser2.h"
#include "execution.h"
#include "logs.h"

pid_t curr_fg_pid ;
processList* head = NULL; // essentially maintains a queue of processes that have been backgrounded
int job_number = 0;
char* prevpwd = NULL;
 char* homedir;
int flag = 0;
pid_t shell_pgid = 0; // shell's own process group id
volatile sig_atomic_t abort_sequence = 0;
volatile sig_atomic_t in_sequence = 0;



/*void disable_echo(void) {
    struct termios t;
    if (tcgetattr(STDIN_FILENO, &t) == 0) {
        t.c_lflag &= ~ECHO;
        tcsetattr(STDIN_FILENO, TCSANOW, &t);
    }
}*/

static void cleanup_and_exit_on_eof() {
  // Persist logs before exiting
  logs_save();

  // Kill background processes
  processList *p = head;
  printf("logout\n");
  fflush(stdout);
  while (p) {
    kill(-p->pid, SIGKILL);
    kill(p->pid, SIGKILL);
    p = p->next;
  }
  if (curr_fg_pid > 0) {
    kill(-curr_fg_pid, SIGKILL);
    kill(curr_fg_pid, SIGKILL);
  }  

  // a process can have handlers for sigstp and sigint, but not for sigkill or sigstop
  
  fflush(stdout);
  exit(0);
}

void handle_ctrl_c(int sig) {
  abort_sequence = 1; // always mark abort for current sequence
  if (curr_fg_pid > 0) {
    kill(-curr_fg_pid, SIGINT); // send to the whole foreground job group
  }
}
void hande_ctrl_z(int sig)
{
    (void)sig;
    if (curr_fg_pid > 0) {
        /* forward SIGTSTP to the foreground process group */
        kill(-curr_fg_pid, SIGTSTP);
    } else {
        /* No foreground job — move to next line so prompt appears cleanly again */
        const char nl = '\n';
        write(STDOUT_FILENO, &nl, 1); // should have just put printf
    }
}
int main()
{
   char *command = NULL;
   char *cwd = getcwd(NULL, 0);
   char *currentdir = getcwd(NULL, 0);
   homedir = cwd;

   char *displaystr = NULL;

   /* setup signal handler for Ctrl-C */
   struct sigaction sa;
   memset(&sa, 0, sizeof(sa));
   sa.sa_handler = handle_ctrl_c;
   sigemptyset(&sa.sa_mask);
   sa.sa_flags = SA_RESTART;
   if (sigaction(SIGINT, &sa, NULL) == -1) {
       perror("sigaction");
       exit(1);
   }

   /* setup handler for Ctrl-Z (SIGTSTP): forward to foreground process group */
   struct sigaction sa_tstp;
   memset(&sa_tstp, 0, sizeof(sa_tstp));
   sa_tstp.sa_handler = hande_ctrl_z;
   sigemptyset(&sa_tstp.sa_mask);
   sa_tstp.sa_flags = SA_RESTART;
   if (sigaction(SIGTSTP, &sa_tstp, NULL) == -1) {
       /* best-effort */
   }

   /* ignore terminal stop signals so shell isn't suspended during tcsetpgrp swaps */
   struct sigaction ign; memset(&ign, 0, sizeof(ign)); ign.sa_handler = SIG_IGN;
   sigaction(SIGTTOU, &ign, NULL);
   sigaction(SIGTTIN, &ign, NULL);

   /* put shell in its own process group and make it foreground controller */
   pid_t self = getpid();
   if (setpgid(self, self) == -1) {
       /* ignore if already set */
   }
   shell_pgid = self;
   if (tcsetpgrp(STDIN_FILENO, shell_pgid) == -1) {
       /* best-effort; continue even if it fails */
   }

   /* initial prompt */
   logs_init();
   displaystr = addTilde(currentdir, homedir);
   command = UserPrompt(displaystr);

   /* immediate EOF before loop */
   if (command == NULL) {
       cleanup_and_exit_on_eof();
   }

   while (1) {
       /* protect against NULL */
       if (command == NULL) {
           cleanup_and_exit_on_eof();
       }

       /* check for "exit" */
       if (strcmp("exit", command) == 0) {
           logs_save();
           free(command);
           free(displaystr);
           free(currentdir);
           break;
       }

       /* re-prompt for empty input; free old buffer each time and handle EOF */
       while (command != NULL && strcmp(command, "") == 0) {
           free(command);
           command = UserPrompt(displaystr);
           if (command == NULL) {
               cleanup_and_exit_on_eof();
           }
       }
        checkProcess();
       /* tokenize and run */
       int num_tokens = 3;
       Token *thetokens = tokenize_line(command, &num_tokens);
       if (thetokens != NULL) {
           AST *myast = parse(thetokens);
           if (myast != NULL) {
               ShellCmd *curr = myast->head;
               if (myast->is_background)
                   curr->separator = SEP_BACKGROUND;
               /* clear any stale Ctrl-C from previous prompt before starting a new sequence */
               abort_sequence = 0;
               /* record command in persistent history unless it contains a 'log' atomic */
               logs_try_add(command, myast);
               run_code(curr);
           }
           free_tokens(thetokens, num_tokens);
       }

       /* done with this command */
       free(command);
       free(displaystr);
       free(currentdir);

       /* prepare next prompt */
       currentdir = getcwd(NULL, 0);
       displaystr = addTilde(currentdir, homedir);
       command = UserPrompt(displaystr);

       /* handle immediate EOF after a sequence of commands */
       if (command == NULL) {
           cleanup_and_exit_on_eof();
       }

       /* if prompt returned empty string, loop to re-prompt, guarding against EOF */
       while (command != NULL && strcmp(command, "") == 0) {
           free(command);
           command = UserPrompt(displaystr);
           if (command == NULL) {
               cleanup_and_exit_on_eof();
           }
       }
       checkProcess();
       /* show background jobs */
      // printAllthings();
   }

   /* Clean normal exit (user typed "exit") */
   /* also ensure background processes are killed on normal exit */
   if (head != NULL) {
       processList *p = head;
       printf("logout\n");
       while (p) {
           if (p->pid > 0) {
               kill(-p->pid, SIGKILL);
               kill(p->pid, SIGKILL);
           }
           p = p->next;
       }
   }
   if (curr_fg_pid > 0) {
       kill(-curr_fg_pid, SIGKILL);
       kill(curr_fg_pid, SIGKILL);
   }
   /* save logs on normal exit */
   logs_save();
   fflush(stdout);
   return 0;
}