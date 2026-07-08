#include "input.h"


// LLM generated code


char* select_device() {
    pcap_if_t *alldevs; // Head of the device list
    pcap_if_t *device;  // Iterator for the list
    char errbuf[PCAP_ERRBUF_SIZE];
    
    // An array to store pointers to the device structs for easy selection
    pcap_if_t *devices_array[32]; // Max 32 devices, adjust if needed
    int i = 0;

    // 1. Find all available devices
    if (pcap_findalldevs(&alldevs, errbuf) == -1) {
        fprintf(stderr, "Error in pcap_findalldevs: %s\n", errbuf);
        return NULL;
    }

    // 2. Display the list and store device pointers
    printf("[C-Shark] Searching for available interfaces... Found!\n");
    for (device = alldevs; device != NULL; device = device->next) {
        // Limit to the size of our array
        if (i < 32) {
            printf("%d. %s", (i + 1), device->name);
            if (device->description) {
                printf(" (%s)\n", device->description);
            } else {
                printf(" (No description available)\n");
            }
            devices_array[i] = device; // Store the pointer
            i++;
        }
    }

    if (i == 0) {
        printf("No interfaces found. Make sure you have privileges.\n");
        pcap_freealldevs(alldevs);
        return NULL;
    }

    // 3. Get user input
    int choice = 0;
    printf("\nSelect an interface to sniff (1-%d): ", i);
    int result = scanf("%d", &choice);
    
    if (result == EOF) {
        printf("\nEOF detected (Ctrl+D). Exiting program...\n");
        extern void set_eof_flag();
        set_eof_flag();
        pcap_freealldevs(alldevs);
        return NULL;
    }
    
    if (result != 1 || choice < 1 || choice > i) {
        printf("Invalid selection.\n");
        pcap_freealldevs(alldevs); // Clean up before returning
        return NULL;
    }

    // 4. Get the selected device name
    pcap_if_t *selected_device = devices_array[choice - 1];

    // Important: We must copy the device name before freeing the list
    char *device_name = strdup(selected_device->name);
    if (device_name == NULL) {
        fprintf(stderr, "Could not duplicate device name.\n");
        pcap_freealldevs(alldevs);
        return NULL;
    }

    // 5. Free the memory used by the device list
    pcap_freealldevs(alldevs);

    // 6. Return the copied name
    return device_name;
}

// LLm generated code


/* LLM Generated */

int get_mode() {
    // Check if EOF flag is already set (from packet capture)
    extern volatile sig_atomic_t g_eof_received;
    if (g_eof_received) {
        return -2; // Return EOF signal immediately
    }
    
    printf("\n--- Main Menu ---\n");
    printf("1. Start Sniffing (All Packets)\n");
    printf("2. Start Sniffing (With Filters)\n");
    printf("3. Inspect Last Session\n");
    printf("4. Exit C-Shark\n");
    printf("Enter your choice (1-4): ");

    int choice = 0;
    int result = scanf("%d", &choice);
    
    if (result == EOF) {
        // EOF detected (Ctrl+D) - set global flag
        extern void set_eof_flag();
        set_eof_flag();
        return -2; // Special return value for EOF
    }
    
    if (result != 1) {
        // Clear the input buffer in case of non-integer input
        int c;
        while ((c = getchar()) != '\n' && c != EOF);
        if (c == EOF) {
            extern void set_eof_flag();
            set_eof_flag();
            return -2; // EOF during cleanup
        }
        return -1; // Invalid choice
    }

    if (choice < 1 || choice > 4) {
        return -1; // Invalid choice
    }

    return choice;
}

const char* get_filter_expression() {
    int choice = 0;
    printf("\n--- Select a Filter ---\n");
    printf("1. TCP\n");
    printf("2. UDP\n");
    printf("3. ARP\n");
    printf("4. HTTP (port 80)\n");
    printf("5. HTTPS (port 443)\n");
    printf("6. DNS (port 53)\n");
    printf("Enter filter choice (1-6): ");

    int result = scanf("%d", &choice);
    
    if (result == EOF) {
        printf("\nEOF detected (Ctrl+D). Exiting program...\n");
        extern void set_eof_flag();
        set_eof_flag();
        return NULL; // EOF detected
    }
    
    if (result != 1) {
        return NULL; // Non-integer input
    }

    switch (choice) {
        case 1:
            return "tcp";
        case 2:
            return "udp";
        case 3:
            return "arp";
        case 4:
            return "port 80";
        case 5:
            return "port 443";
        case 6:
            return "port 53";
        default:
            printf("Invalid filter choice.\n");
            return NULL;
    }
}