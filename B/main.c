#include "libraries.h"
#include "input.h"
#include "sniffing.h"
// I also need to install some signal handlers here.

pcap_t *g_pcap_handle = NULL;

int main() {
    printf("[C-Shark] The Command-Line Packet Predator\n");
    printf(" ================================ \n");
    
    char* device = NULL; 

    struct sigaction sa;
    sa.sa_handler = handle_sigint; // Set our custom handler
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESTART; // Restart functions if interrupted by handler
    if (sigaction(SIGINT, &sa, NULL) == -1) {
        perror("Error: cannot handle SIGINT");
        return 1;
    }

    while (1) { // Loop to keep the menu running
        // Check global EOF flag before prompting for input
        extern volatile sig_atomic_t g_eof_received;
        if (g_eof_received) {
            printf("\nEOF detected (Ctrl+D). Exiting C-Shark...\n");
            if (device) free(device);
            // Free any stored packets before exiting
            for (int i = 0; i < stored_packet_count; i++) {
                free(packet_storage[i]->data);
                free(packet_storage[i]);
            }
            return 0;
        }
        
        int mode = get_mode();
        
        // Check if EOF was received in get_mode
        if (mode == -2 || g_eof_received) {
            printf("\nEOF detected (Ctrl+D). Exiting C-Shark...\n");
            if (device) free(device);
            // Free any stored packets before exiting
            for (int i = 0; i < stored_packet_count; i++) {
                free(packet_storage[i]->data);
                free(packet_storage[i]);
            }
            return 0;
        }

        switch (mode) {
            case 1: // Sniff All
            case 2: // Sniff with Filter
                if (!device) {
                    device = select_device();
                    if (!device) {
                        printf("Device selection failed. Returning to menu.\n");
                        continue; // Go back to the start of the loop
                    }
                }
                start_sniffing(device, mode);
                break;
            
            case 3: // Inspect Last Session
                inspect_session();
                break;
            
            case 4: // Exit
                printf("Exiting C-Shark...\n");
                if (device) free(device);
                // Free any stored packets before exiting
                for (int i = 0; i < stored_packet_count; i++) {
                    free(packet_storage[i]->data);
                    free(packet_storage[i]);
                }
                return 0;

            default:
                printf("Invalid choice. Please try again.\n");
                break;
        }
    }
    return 0;
}