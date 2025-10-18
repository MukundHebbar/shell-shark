
/* LLM Generated */

#include "sniffing.h"
#include "input.h"
#include <sys/types.h> 


// Define the global storage array and counter
struct stored_packet* packet_storage[MAX_PACKETS];
int stored_packet_count = 0;

// Global flag to track EOF (Ctrl+D) - when set, program exits immediately
volatile sig_atomic_t g_eof_received = 0;

// Function to set the EOF flag (for direct program exit)
void set_eof_flag() {
    g_eof_received = 1;
}

// Function to check for EOF on stdin using select with timeout
int check_stdin_eof() {
    fd_set readfds;
    struct timeval tv;
    
    FD_ZERO(&readfds);
    FD_SET(STDIN_FILENO, &readfds);
    
    // Set timeout to 0 for non-blocking check
    tv.tv_sec = 0;
    tv.tv_usec = 0;
    
    int ret = select(STDIN_FILENO + 1, &readfds, NULL, NULL, &tv);
    
    if (ret > 0 && FD_ISSET(STDIN_FILENO, &readfds)) {
        // Data available on stdin, check if it's EOF
        char c;
        int n = read(STDIN_FILENO, &c, 1);
        if (n == 0) {
            // EOF detected - set global flag for immediate exit
            g_eof_received = 1;
            return 1;
        } else if (n > 0) {
            // Put the character back (simplification - we just ignore it)
            // In a real implementation, you might want to handle this better
        }
    }
    
    return 0;
}

void handle_sigint(int signal) {
    if (g_pcap_handle != NULL) {
        printf("\nInterrupt received. Stopping capture...\n");
        pcap_breakloop(g_pcap_handle);
    }
}

void parse_arp_header(const uint8_t *packet) {
    // Cast packet to the standard ARP header structure
    const struct ether_arp *arp_header = (const struct ether_arp *)packet;

    // Line 1: Operation, Sender IP, Target IP
    uint16_t op = ntohs(arp_header->ea_hdr.ar_op);
    printf("L3 (ARP): Operation: ");
    switch(op) {
        case ARPOP_REQUEST:
            printf("Request (%u)", op);
            break;
        case ARPOP_REPLY:
            printf("Reply (%u)", op);
            break;
        default:
            printf("Unknown (%u)", op);
            break;
    }
    printf(" | Sender IP: %u.%u.%u.%u | Target IP: %u.%u.%u.%u\n",
           arp_header->arp_spa[0], arp_header->arp_spa[1],
           arp_header->arp_spa[2], arp_header->arp_spa[3],
           arp_header->arp_tpa[0], arp_header->arp_tpa[1],
           arp_header->arp_tpa[2], arp_header->arp_tpa[3]);

    // Line 2: Sender MAC, Target MAC
    printf("Sender MAC: ");
    for (int i = 0; i < ETHER_ADDR_LEN; i++) {
        printf("%02x%s", arp_header->arp_sha[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
    }
    printf(" | Target MAC: ");
    for (int i = 0; i < ETHER_ADDR_LEN; i++) {
        printf("%02x%s", arp_header->arp_tha[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
    }
    printf("\n");

    // Line 3: HW Type, Proto Type, HW Len, Proto Len
    printf("HW Type: %u | Proto Type: 0x%04x | HW Len: %u | Proto Len: %u\n",
           ntohs(arp_header->ea_hdr.ar_hrd),
           ntohs(arp_header->ea_hdr.ar_pro),
           arp_header->ea_hdr.ar_hln,
           arp_header->ea_hdr.ar_pln);
}


void packet_handler_all(uint8_t* user_data, const struct pcap_pkthdr *pkthdr, const uint8_t *packet) {
    // Cast the user_data back to its original type (a counter)
    int *packet_count = (int *)user_data;
    (*packet_count)++;

    struct callback_args *args = (struct callback_args *)user_data;
    args->packet_count++; 


    if (args->mode == 2) {
        const struct ip *ip_header = (const struct ip *)(packet + 14);
        // This logic is a simplified check. A full check would be more complex.
        if (ip_header->ip_p == IPPROTO_TCP) {
            const struct tcphdr *tcp_header = (const struct tcphdr *)(packet + 14 + (ip_header->ip_hl * 4));
            uint16_t dest_port = ntohs(tcp_header->dest);
            uint16_t src_port = ntohs(tcp_header->source);

            // If the filter is for a specific port, but this packet isn't on that port, skip printing.
            if ((strcmp(args->filter_exp, "port 80") == 0 && src_port != 80 && dest_port != 80) ||
                (strcmp(args->filter_exp, "port 443") == 0 && src_port != 443 && dest_port != 443)) {
                return; // Silently drop this packet from display
            }
        } else if (ip_header->ip_p == IPPROTO_UDP) {
             const struct udphdr *udp_header = (const struct udphdr *)(packet + 14 + (ip_header->ip_hl * 4));
             uint16_t dest_port = ntohs(udp_header->dest);
             uint16_t src_port = ntohs(udp_header->source);
             if (strcmp(args->filter_exp, "port 53") == 0 && src_port != 53 && dest_port != 53) {
                 return; // Silently drop
             }
        }
    }



     if (stored_packet_count < MAX_PACKETS) {
        struct stored_packet *sp = malloc(sizeof(struct stored_packet));
        if (sp) {
            sp->header = *pkthdr;
            sp->data = malloc(pkthdr->caplen);
            if (sp->data) {
                memcpy(sp->data, packet, pkthdr->caplen);
                packet_storage[stored_packet_count] = sp;
                stored_packet_count++;
            } else {
                free(sp);
            }
        }
    }

    // 1. Print the Packet ID
    printf("-----------------------------------------\n");
    printf("Packet #%d | ", args->packet_count);

    // 2. Print the Timestamp
    // The timestamp from pkthdr is in seconds and microseconds
    printf("Timestamp: %ld.%06ld | ", pkthdr->ts.tv_sec, pkthdr->ts.tv_usec);

    // 3. Print the Packet Length
    printf("Length: %d bytes\n", pkthdr->len);

 
    
 /**  // 4. Print the Hex Dump of the first 16 bytes
    printf("Hex Dump (first 16 bytes):\n");
    for (int i = 0; i < 16 && i < pkthdr->len; i++) {
        printf("%02x ", packet[i]);
        if ((i + 1) % 8 == 0) {
             printf(" "); // Add an extra space after 8 bytes for readability
        }
    }
    printf("\n"); 
    */  

   const struct ethernet_header *eth_header = (const struct ethernet_header *)packet; // type casting 
   uint16_t type = ntohs(eth_header->ether_type);
    // we need to decode this to print and to check if this is the packet we are interested in or not.




   printf("L2 (Ethernet): Dst MAC: ");
for (int i = 0; i < ETHER_ADDR_LEN; i++) {  // we dont need ntohs here because we are reading a single byte at a time
   printf("%02x%s", eth_header->dest_mac[i], (i < ETHER_ADDR_LEN - 1) ? ":" : " | ");
}

// Print Source MAC
printf("Src MAC: ");
for (int i = 0; i < ETHER_ADDR_LEN; i++) {
    printf("%02x%s", eth_header->src_mac[i], (i < ETHER_ADDR_LEN - 1) ? ":" : " | \n");
}

printf("EtherType: ");
switch (type) {
    case 0x0800: // IPv4
        printf("IPv4 (0x%04x)\n", type);
        parse_ipv4_header(packet+14); // offset so that the parse function operates after the mac address part
        break;
    case 0x0806: // ARP
        printf("ARP (0x%04x)\n", type);
        parse_arp_header(packet + 14);
        break;
    case 0x86DD: // IPv6
        printf("IPv6 (0x%04x)\n", type);
        parse_ipv6_header(packet+14) ; 
        break;
    default:
        printf("Unknown (0x%04x)\n", type);
        break;
}


    

}

/* LLM Generated */

void start_sniffing(const char *device_name, int mode) {
    pcap_t *handle;
    char errbuf[PCAP_ERRBUF_SIZE];
    int packet_count = 0;
    struct bpf_program fp; // To hold the compiled filter
    const char *filter_exp = NULL; // To hold the filter string

    struct callback_args args;
    args.packet_count = 0;
    args.mode = mode;
    args.filter_exp = NULL; // Will be set if mode is 2

    // Reset EOF flag
    g_eof_received = 0;

    // --- ADD THIS BLOCK TO CLEAR THE PREVIOUS SESSION ---
    printf("Clearing previous session data...\n");
    for (int i = 0; i < stored_packet_count; i++) {
        free(packet_storage[i]->data); // Free the copied packet data
        free(packet_storage[i]);      // Free the struct itself
        packet_storage[i] = NULL;
    }
    stored_packet_count = 0; // Reset the counter

    // 1. Open the device for capturing with 1 second timeout
    handle = pcap_open_live(device_name, BUFSIZ, 1, 1000, errbuf);
    if (handle == NULL) {
        fprintf(stderr, "Could not open device %s: %s\n", device_name, errbuf);
        return;
    }


     // --- ADD THIS LINE ---
    // Set the global handle so the signal handler can access it
    g_pcap_handle = handle;

    // 2. If mode is 2, get and apply the filter
    if (mode == 2) {
        filter_exp = get_filter_expression();
        args.filter_exp = filter_exp; // Store filter in our struct
        if (filter_exp == NULL) {
            pcap_close(handle);
            g_pcap_handle = NULL;
            return; // Exit if filter selection was invalid
        }

        printf("Using filter: \"%s\"\n", filter_exp);

        // Compile the filter string into a BPF program
        if (pcap_compile(handle, &fp, filter_exp, 0, PCAP_NETMASK_UNKNOWN) == -1) {
            fprintf(stderr, "Couldn't parse filter %s: %s\n", filter_exp, pcap_geterr(handle));
            pcap_close(handle);
            g_pcap_handle = NULL;
            return;
        }

        // Apply the compiled filter to the capture session
        if (pcap_setfilter(handle, &fp) == -1) {
            fprintf(stderr, "Couldn't install filter %s: %s\n", filter_exp, pcap_geterr(handle));
            pcap_close(handle);
            g_pcap_handle = NULL;
            return;
        }
        
        // Free the compiled filter program memory
        pcap_freecode(&fp);
    }

    // 3. Start the capture loop with polling for EOF
    printf("Sniffing started on %s... Press Ctrl+C/Ctrl+D to stop.\n", device_name);
    
    // Use pcap_dispatch instead of pcap_loop to allow periodic checking for EOF
    while (!g_eof_received) {
        // Process packets for up to 1 second
        int result = pcap_dispatch(handle, -1, packet_handler_all, (uint8_t *)&args);
        
        if (result == -1) {
            // Error occurred
            fprintf(stderr, "Error reading packets: %s\n", pcap_geterr(handle));
            break;
        } else if (result == -2) {
            // pcap_breakloop was called (Ctrl+C)
            break;
        }
        
        // Check for EOF on stdin
        if (check_stdin_eof()) {
            printf("\nEOF detected (Ctrl+D). Stopping capture...\n");
            g_eof_received = 1;
            break;
        }
    }

    // 4. Clean up
    printf("\nSniffing finished. Closing handle.\n");
    pcap_close(handle);
    g_pcap_handle = NULL;
}

/* LLM Generated  stop */



void parse_ipv4_header(const uint8_t *packet) { // we will be receiving a packet that has - 14 offset
    const struct ipv4_header *ip_header = (const struct ipv4_header *)packet;
    char source_ip[INET_ADDRSTRLEN];
    char dest_ip[INET_ADDRSTRLEN];

    // Convert binary IPs to readable strings
    inet_ntop(AF_INET, &(ip_header->ip_src), source_ip, INET_ADDRSTRLEN);
    inet_ntop(AF_INET, &(ip_header->ip_dst), dest_ip, INET_ADDRSTRLEN);

    printf("L3 (IPv4): Src IP: %s | Dst IP: %s | ", source_ip, dest_ip);
    
    int mode =-1; // 0 for tcp , 1 for udp , 2 for arp , -1 for unknown
    
    // Identify the protocol
    
    printf("Protocol: ");
  uint16_t protocol = (ip_header->ip_p);
uint32_t header_length_bytes = (ip_header->ip_vhl & 0x0f) * 4; 
    switch (protocol) {
        case IPPROTO_TCP:
           mode = 0;
        printf("TCP (%d) | ", ip_header->ip_p);
            break;
        case IPPROTO_UDP:
        mode = 1 ;     
        printf("UDP (%d) | ", ip_header->ip_p);
            break;
        default:
        mode = -1;
         printf("Unknown (%d) | ", ip_header->ip_p);
            break;
    }

    // Print TTL, Packet ID, and Total Length
    // Use ntohs() to convert 2-byte values from network to host byte order
    printf("TTL: %d \nID: 0x%04x | Total Length: %d | ",
           ip_header->ip_ttl,
           ntohs(ip_header->ip_id),
           ntohs(ip_header->ip_len));

    // Assume a 20-byte header length
    printf("Header Length: 20 bytes\n");

    if(mode == 0 )
    {    uint16_t ip_total_len = ntohs(ip_header->ip_len); // Get total IP length
        parse_tcp_header_standard(packet ,   header_length_bytes , ip_total_len);
    } 
    else if(mode == 1)
    {
        parse_udp_header(packet , header_length_bytes);
    }
  
}

void parse_ipv6_header(const uint8_t *packet) {
    // Cast the packet data to the standard IPv6 header struct
    const struct ip6_hdr *ip6_header = (const struct ip6_hdr *)packet;
    
    char source_ip[INET6_ADDRSTRLEN];
    char dest_ip[INET6_ADDRSTRLEN];

    // --- Get Source and Destination IPs ---
    // Convert the binary IPv6 addresses to human-readable strings
    inet_ntop(AF_INET6, &(ip6_header->ip6_src), source_ip, INET6_ADDRSTRLEN);
    inet_ntop(AF_INET6, &(ip6_header->ip6_dst), dest_ip, INET6_ADDRSTRLEN);
    printf("L3 (IPv6): Src IP: %s | Dst IP: %s\n", source_ip, dest_ip);
     
    int mode =-1; // 0 for tcp , 1 for udp , 2 for arp , -1 for unknown


    // --- Get Traffic Class, Flow Label, Payload Length, Next Header, and Hop Limit ---
    
    // The first 32 bits of the header contain Version, Traffic Class, and Flow Label.
    // We need to convert this 32-bit field from network to host byte order.
    uint32_t flow_and_class = ntohl(ip6_header->ip6_flow);

    // Extract the Traffic Class (8 bits) and Flow Label (20 bits) using bitwise operations
    uint8_t traffic_class = (flow_and_class >> 20) & 0xFF;
    uint32_t flow_label = flow_and_class & 0xFFFFF;

    printf("Traffic Class: 0x%02x | Flow Label: 0x%05x\n", traffic_class, flow_label);

    // Convert the 16-bit payload length from network to host byte order
    uint16_t payload_len = ntohs(ip6_header->ip6_plen);

   uint32_t header_length_bytes = 40;

    // --- Get Next Header ---
    printf("Next Header: ");
    switch (ip6_header->ip6_nxt) {
        case IPPROTO_TCP:
        mode = 0;    
        printf("TCP (%u) | ", ip6_header->ip6_nxt);
            break;
        case IPPROTO_UDP:
        mode = 1;
            printf("UDP (%u) | ", ip6_header->ip6_nxt);
            break;
        case IPPROTO_ICMPV6:
            printf("ICMPv6 (%u) | ", ip6_header->ip6_nxt);
            break;
        default:
            printf("Unknown (%u) | ", ip6_header->ip6_nxt);
            break;
    } 
    printf("Hop Limit: %u | " , ip6_header->ip6_hlim);
    printf("Traffic Class: 0x%02x | Flow Label: 0x%05x | ", traffic_class , flow_label);
     printf("Payload Length: %u \n", payload_len);

     if(mode == 0)
     {
     uint16_t ip_total_len = 40 + ntohs(ip6_header->ip6_plen);
        parse_tcp_header_standard(packet , 40 ,ip_total_len);
     
    } 

    else if(mode == 1)
    {  // printf(" | hello | ");
        parse_udp_header(packet , header_length_bytes);
    }
    }


#include <ctype.h> // Required for the isprint() function

/**
 * @brief Parses the UDP header and the application layer payload.
 *
 * @param ip_packet A pointer to the start of the IP packet (IPv4 or IPv6).
 * @param ip_header_len The length of the IP header in bytes.
 */
void parse_udp_header(const uint8_t *ip_packet, uint32_t ip_header_len) {
    // The UDP header starts right after the IP header.
    const struct udphdr *udp_header = (const struct udphdr *)(ip_packet + ip_header_len);

    // --- L4 PARSING: Get and print ports, length, and checksum ---
    uint16_t src_port = ntohs(udp_header->source);
    uint16_t dest_port = ntohs(udp_header->dest);

    printf("L4 (UDP): Src Port: %u", src_port);
    if (src_port == 53 || dest_port == 53) {
        printf(" (DNS)");
    }
    printf(" | Dst Port: %u", dest_port);
    // Note: The DNS check on dest_port was missing in your provided code
    if (src_port == 53 || dest_port == 53) {
        // No print needed here, handled above
    }

    uint16_t udp_len = ntohs(udp_header->len);
    printf(" | Length: %u | Checksum: 0x%04x\n", udp_len, ntohs(udp_header->check));

    // --- L7 PAYLOAD PARSING ---
    // The UDP header has a fixed size of 8 bytes.
    const uint32_t udp_header_len = 8;
    
    // The payload starts right after the UDP header.
    const uint8_t *payload = (const uint8_t *)(ip_packet + ip_header_len + udp_header_len);
    
    // The payload length is the total UDP length minus the UDP header length.
    uint32_t payload_len = udp_len - udp_header_len;

    if (payload_len > 0) {
        printf("L7 (Payload): ");
        if (src_port == 53 || dest_port == 53) {
            printf("Identified as DNS on port 53");
        } else {
            printf("Unknown Protocol");
        }
        printf(" - %u bytes\n", payload_len);

        // Display Payload Hex Dump
        printf("Data (first 64 bytes):\n");
        for (int i = 0; i < 64 && i < payload_len; i += 16) {
            // Print Hex Part
            for (int j = 0; j < 16; j++) {
                if (i + j < payload_len) {
                    printf("%02x ", payload[i + j]);
                } else {
                    printf("   "); // Pad with spaces
                }
            }
            printf(" ");

            // Print ASCII Part
            for (int j = 0; j < 16; j++) {
                if (i + j < payload_len) {
                    if (isprint(payload[i + j])) {
                        printf("%c", payload[i + j]);
                    } else {
                        printf("."); // Use a dot for non-printable characters
                    }
                }
            }
            printf("\n");
        }
    }
}




void parse_tcp_header_standard(const uint8_t *ip_packet, uint32_t ip_header_len ,uint8_t ip_total_len) {
    // Cast to the standard tcphdr struct
    const struct tcphdr *tcp_header = (const struct tcphdr *)(ip_packet + ip_header_len);

    // Get Ports (requires ntohs)
    uint16_t src_port = ntohs(tcp_header->source);
    uint16_t dest_port = ntohs(tcp_header->dest);
     uint32_t tcp_header_len = tcp_header->doff * 4;
     const uint8_t *tcp_segment = ip_packet + ip_header_len;
    printf("Src Port: %u | Dst Port: %u\n", src_port, dest_port);

    // Get Sequence and Ack Numbers (requires ntohl)
    printf("Seq Num: %u | Ack Num: %u\n", ntohl(tcp_header->seq), ntohl(tcp_header->ack));

    // Calculate Header Length from the 'doff' (data offset) field
    // The length is in 4-byte words, so multiply by 4.
    uint32_t header_len_bytes = tcp_header->doff * 4;
    printf("Header Length: %u bytes\n", header_len_bytes);

    // Decode Flags (the standard names are th_fin, th_syn, etc.)
    printf("Flags: ");
    if (tcp_header->fin) printf("[FIN] ");
    if (tcp_header->syn) printf("[SYN] ");
    if (tcp_header->rst) printf("[RST] ");
    if (tcp_header->psh) printf("[PSH] ");
    if (tcp_header->ack) printf("[ACK] ");
    if (tcp_header->urg) printf("[URG] ");
    printf("\n");

    // Window and Checksum (requires ntohs)
    printf("Window Size: %u | Checksum: 0x%04x\n", ntohs(tcp_header->window), ntohs(tcp_header->check));
     parse_payload(ip_total_len, ip_header_len, tcp_header_len, tcp_segment);
}



void parse_payload(uint16_t ip_total_len, uint32_t ip_header_len, uint32_t tcp_header_len, const uint8_t *tcp_segment) {
    // --- Calculate Payload Start and Length ---
    const uint8_t *payload = tcp_segment + tcp_header_len;
    uint32_t payload_len = ip_total_len - (ip_header_len + tcp_header_len);

    if (payload_len == 0) {
        printf("L7 (Payload): No payload data.\n");
        return;
    }
    
    // --- Identify Application Protocol ---
    const struct tcphdr *tcp_header = (const struct tcphdr *)tcp_segment;
    uint16_t src_port = ntohs(tcp_header->source);
    uint16_t dest_port = ntohs(tcp_header->dest);
    
    printf("L7 (Payload): ");
    int port_known = 0;
    if (src_port == 443 || dest_port == 443) {
        printf("Identified as HTTPS/TLS on port 443");
        port_known = 1;
    } else if (src_port == 80 || dest_port == 80) {
        printf("Identified as HTTP on port 80");
        port_known = 1;
    } else if (src_port == 53 || dest_port == 53) {
        printf("Identified as DNS on port 53");
        port_known = 1;
    } else {
        printf("Unknown Protocol");
    }
    printf(" - %u bytes\n", payload_len);

    // --- Display Payload Hex Dump ---
    printf("Data (first 64 bytes):\n");
    for (int i = 0; i < 64 && i < payload_len; i += 16) {
        // Print Hex Part
        for (int j = 0; j < 16; j++) {
            if (i + j < payload_len) {
                printf("%02x ", payload[i + j]);
            } else {
                printf("   "); // Pad with spaces if less than 16 bytes
            }
        }
        printf(" ");

        // Print ASCII Part
        for (int j = 0; j < 16; j++) {
            if (i + j < payload_len) {
                // Use isprint() to check if the character is printable
                if (isprint(payload[i + j])) {
                    printf("%c", payload[i + j]);
                } else {
                    printf("."); // Print a dot for non-printable characters
                }
            }
        }
        printf("\n");
    }
}

void inspect_session() {
    printf("\n--- Inspecting Last Session ---\n");

    if (stored_packet_count == 0) {
        printf("No sniffing session has been run yet, or no packets were captured.\n");
        return;
    }

    printf("Displaying summary of %d captured packets:\n", stored_packet_count);
    for (int i = 0; i < stored_packet_count; i++) {
        struct stored_packet *sp = packet_storage[i];
        // Create a simple summary for the list
        printf("  Packet #%-5d | Length: %d bytes\n", i + 1, sp->header.len);
    }
    printf("-----------------------------------------\n");

    int choice = 0;
    printf("Enter Packet ID to inspect (or 0 to return to menu): ");
    if (scanf("%d", &choice) != 1 || choice < 0 || choice > stored_packet_count) {
        printf("Invalid selection.\n");
        return;
    }

    if (choice > 0) {
        struct stored_packet *sp = packet_storage[choice - 1];
        reparse_packet(choice, &sp->header, sp->data);
    }
}


/* LLM Generated */

/**
 * @brief Performs a complete, self-contained, layer-by-layer analysis of a single
 * stored packet, including byte offsets and a formatted data dump.
 *
 * @param id The packet's display ID.
 * @param pkthdr A pointer to the packet's metadata header.
 * @param packet A pointer to the raw packet data.
 */
void reparse_packet(int id, const struct pcap_pkthdr *pkthdr, const uint8_t *packet) {
    printf("\n--- In-Depth Analysis of Packet #%d ---\n", id);
    printf("Timestamp: %ld.%06ld | Total Length: %d bytes\n", pkthdr->ts.tv_sec, pkthdr->ts.tv_usec, pkthdr->len);
    
    // --- Layer 2: Ethernet Header ---
    printf("\n--- ETHERNET HEADER (Layer 2) ---\n");
    printf("Bytes: 0 - 13\n");
    const struct ethernet_header *eth_header = (const struct ethernet_header *)packet;
    printf("  Dst MAC: ");
    for (int i = 0; i < ETHER_ADDR_LEN; i++) printf("%02x%s", eth_header->dest_mac[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
    printf("\n  Src MAC: ");
    for (int i = 0; i < ETHER_ADDR_LEN; i++) printf("%02x%s", eth_header->src_mac[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
    uint16_t ether_type = ntohs(eth_header->ether_type);
    printf("\n  EtherType: 0x%04x ", ether_type);
    if (ether_type == 0x0800) printf("(IPv4)\n");
    else if (ether_type == 0x86DD) printf("(IPv6)\n");
    else if (ether_type == 0x0806) printf("(ARP)\n");
    else printf("(Unknown)\n");

    const uint8_t *l3_packet = packet + 14;
    uint32_t l3_header_len = 0;
    uint8_t l4_protocol = 0;
    uint16_t ip_total_len = 0;

    // --- Layer 3: IP Header or ARP ---
    if (ether_type == 0x0800) { // IPv4
        const struct ip *ip_header = (const struct ip *)l3_packet;
        l3_header_len = ip_header->ip_hl * 4;
        l4_protocol = ip_header->ip_p;
        ip_total_len = ntohs(ip_header->ip_len);
        
        printf("\n--- IP HEADER (Layer 3 - IPv4) ---\n");
        printf("Bytes: 14 - %u\n", 14 + l3_header_len - 1);
        printf("  Version: %u | Header Length: %u bytes\n", ip_header->ip_v, l3_header_len);
        printf("  Source IP: %s\n", inet_ntoa(ip_header->ip_src));
        printf("  Destination IP: %s\n", inet_ntoa(ip_header->ip_dst));
        printf("  Protocol: %u ", l4_protocol);
        if (l4_protocol == IPPROTO_TCP) printf("(TCP)\n");
        else if (l4_protocol == IPPROTO_UDP) printf("(UDP)\n");
        else printf("(Unknown)\n");
        printf("  TTL: %u | Checksum: 0x%04x\n", ip_header->ip_ttl, ntohs(ip_header->ip_sum));

    } else if (ether_type == 0x86DD) { // IPv6
        const struct ip6_hdr *ip6_header = (const struct ip6_hdr *)l3_packet;
        l3_header_len = 40; // Fixed size
        l4_protocol = ip6_header->ip6_nxt;
        ip_total_len = l3_header_len + ntohs(ip6_header->ip6_plen);

        printf("\n--- IP HEADER (Layer 3 - IPv6) ---\n");
        printf("Bytes: 14 - 53\n");
        // Similar detailed printout for IPv6 could be added here
        printf("  Next Header: %u ", l4_protocol);
         if (l4_protocol == IPPROTO_TCP) printf("(TCP)\n");
        else if (l4_protocol == IPPROTO_UDP) printf("(UDP)\n");
        else printf("(Unknown)\n");
    } else if (ether_type == 0x0806) { // ARP
        const struct ether_arp *arp_header = (const struct ether_arp *)l3_packet;
        l3_header_len = 28; // ARP header is 28 bytes
        
        printf("\n--- ARP HEADER (Layer 3) ---\n");
        printf("Bytes: 14 - 41\n");
        
        uint16_t op = ntohs(arp_header->ea_hdr.ar_op);
        printf("  Operation: ");
        switch(op) {
            case ARPOP_REQUEST:
                printf("Request (%u)\n", op);
                break;
            case ARPOP_REPLY:
                printf("Reply (%u)\n", op);
                break;
            default:
                printf("Unknown (%u)\n", op);
                break;
        }
        
        printf("  Hardware Type: %u | Protocol Type: 0x%04x\n",
               ntohs(arp_header->ea_hdr.ar_hrd),
               ntohs(arp_header->ea_hdr.ar_pro));
        printf("  Hardware Length: %u | Protocol Length: %u\n",
               arp_header->ea_hdr.ar_hln,
               arp_header->ea_hdr.ar_pln);
        
        printf("  Sender MAC: ");
        for (int i = 0; i < ETHER_ADDR_LEN; i++) {
            printf("%02x%s", arp_header->arp_sha[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
        }
        printf("\n  Sender IP: %u.%u.%u.%u\n",
               arp_header->arp_spa[0], arp_header->arp_spa[1],
               arp_header->arp_spa[2], arp_header->arp_spa[3]);
        
        printf("  Target MAC: ");
        for (int i = 0; i < ETHER_ADDR_LEN; i++) {
            printf("%02x%s", arp_header->arp_tha[i], (i < ETHER_ADDR_LEN - 1) ? ":" : "");
        }
        printf("\n  Target IP: %u.%u.%u.%u\n",
               arp_header->arp_tpa[0], arp_header->arp_tpa[1],
               arp_header->arp_tpa[2], arp_header->arp_tpa[3]);
        
        // ARP has no Layer 4 or payload, so skip the rest
        printf("\n--- END OF PACKET ANALYSIS ---\n");
        return;
    }

    // --- Layer 4: Transport Header ---
    const uint8_t *l4_packet = l3_packet + l3_header_len;
    uint32_t l4_header_len = 0;
    if (l4_protocol == IPPROTO_TCP) {
        const struct tcphdr *tcp_header = (const struct tcphdr *)l4_packet;
        l4_header_len = tcp_header->doff * 4;
        printf("\n--- TCP HEADER (Layer 4) ---\n");
        printf("Bytes: %u - %u\n", 14 + l3_header_len, 14 + l3_header_len + l4_header_len - 1);
        printf("  Source Port: %u | Destination Port: %u\n", ntohs(tcp_header->source), ntohs(tcp_header->dest));
        printf("  Sequence: %u | Acknowledgment: %u\n", ntohl(tcp_header->seq), ntohl(tcp_header->ack));
        printf("  Header Length: %u bytes\n", l4_header_len);
        printf("  Flags: ");
        if (tcp_header->fin) printf("[FIN] "); if (tcp_header->syn) printf("[SYN] "); if (tcp_header->rst) printf("[RST] ");
        if (tcp_header->psh) printf("[PSH] "); if (tcp_header->ack) printf("[ACK] "); if (tcp_header->urg) printf("[URG] ");
        printf("\n");

    } else if (l4_protocol == IPPROTO_UDP) {
        const struct udphdr *udp_header = (const struct udphdr *)l4_packet;
        l4_header_len = 8; // Fixed size
        printf("\n--- UDP HEADER (Layer 4) ---\n");
        printf("Bytes: %u - %u\n", 14 + l3_header_len, 14 + l3_header_len + l4_header_len - 1);
        printf("  Source Port: %u | Destination Port: %u\n", ntohs(udp_header->source), ntohs(udp_header->dest));
        printf("  Length: %u | Checksum: 0x%04x\n", ntohs(udp_header->len), ntohs(udp_header->check));
    }

    // --- Layer 5-7: Application Data ---
    const uint8_t *payload = packet + 14 + l3_header_len + l4_header_len;
    uint32_t payload_len = pkthdr->len - (14 + l3_header_len + l4_header_len);

    if (payload_len > 0) {
        printf("\n--- APPLICATION DATA (Layer 5-7) ---\n");
        printf("Bytes: %u - %u\n", 14 + l3_header_len + l4_header_len, pkthdr->len - 1);
        printf("Payload Length: %u bytes\n", payload_len);
        
        // Formatted Hex and ASCII dump
        for (int i = 0; i < payload_len; i += 16) {
            printf("%04X  ", 14 + l3_header_len + l4_header_len + i);
            for (int j = 0; j < 16; j++) {
                if (i + j < payload_len) printf("%02X ", payload[i + j]);
                else printf("   ");
            }
            printf(" ");
            for (int j = 0; j < 16; j++) {
                if (i + j < payload_len) {
                    printf("%c", isprint(payload[i + j]) ? payload[i + j] : '.');
                }
            }
            printf("\n");
        }
    }
    printf("--- END OF PACKET ANALYSIS ---\n");
}