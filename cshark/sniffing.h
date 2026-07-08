
#ifndef SNIFFING_H
/* LLM Generated */

#include "libraries.h"



/* LLM Generated */

#define MAX_PACKETS 3000 // Define the maximum number of packets to store

// A struct to hold a copy of the packet data and its header
struct stored_packet {
    struct pcap_pkthdr header;
    uint8_t *data;
};

// Declare global variables for storing packets
// These will be defined in sniffing.c
extern struct stored_packet* packet_storage[MAX_PACKETS];
extern int stored_packet_count;


/* LLM Generated */
// Add this declaration for a global pcap handle
extern pcap_t *g_pcap_handle;

// Global flag to track if EOF (Ctrl+D) was received - triggers immediate program exit
extern volatile sig_atomic_t g_eof_received;

void handle_sigint(int signal) ;
int check_stdin_eof();
void set_eof_flag();

/* LLM Generated */
// Add this new function prototype for re-parsing a single packet
void reparse_packet(int id, const struct pcap_pkthdr *pkthdr, const uint8_t *packet);

// Add the prototype for the new inspection function
void inspect_session();

// Let's create a struct to pass multiple arguments to the callback
struct callback_args {
    int packet_count;
    int mode;
    const char* filter_exp;
};

// Update the prototype to use the new struct
void packet_handler_all(uint8_t *user_data, const struct pcap_pkthdr *pkthdr, const uint8_t *packet);
void start_sniffing(const char *device_name , int mode) ; // mode represents filter to be used while sniffing
void parse_tcp_header_standard(const uint8_t *ip_packet, uint32_t ip_header_len , uint8_t ip_total_len);
void parse_ipv4_header(const uint8_t *packet);
void parse_ipv6_header(const uint8_t *packet);
void parse_payload(uint16_t ip_total_len, uint32_t ip_header_len, uint32_t tcp_header_len, const uint8_t *tcp_segment);
void parse_udp_header(const uint8_t *ip_packet, uint32_t ip_header_len);
void parse_arp_header(const uint8_t *packet);


#endif
