#ifndef LIBRARIES_H

#define LIBRARIES_H

#include <string.h>
#include <signal.h>
#include <pcap.h>
#include <time.h>
#include <ctype.h>  // this is because we want isprint() function to check if a character is from ascii or not (non printable characters)
#include <sys/types.h>
#include <sys/select.h>
#include <unistd.h>
#include <net/ethernet.h>
#include <netinet/ip.h>
#include <netinet/ip6.h>
#include <netinet/tcp.h>
#include <netinet/udp.h>
#include <netinet/ip_icmp.h>
#include <net/if_arp.h>
#include <netinet/if_ether.h>
#include <arpa/inet.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
// we will also add some struct definitions here to make stuff easy for us

// #define ETHER_ADDR_LEN 6

void handle_sigint(int signal);


// A struct that maps to the Ethernet header
struct ethernet_header {
    uint8_t  dest_mac[ETHER_ADDR_LEN];   // Destination MAC address
    uint8_t  src_mac[ETHER_ADDR_LEN];    // Source MAC address
    uint16_t ether_type;                 // Type of the encapsulated protocol
};

// A struct for the IPv4 header
struct ipv4_header {
    uint8_t  ip_vhl;       // Version and header length
    uint8_t  ip_tos;       // Type of service
    uint16_t ip_len;       // Total length
    uint16_t ip_id;        // Identification
    uint16_t ip_off;       // Fragment offset field
    uint8_t  ip_ttl;       // Time to live
    uint8_t  ip_p;         // Protocol
    uint16_t ip_sum;       // Checksum
    struct in_addr ip_src; // Source address
    struct in_addr ip_dst; // Destination address
}; // this thing was not actually required , could have just used the standard c ipv4 defined type







#endif
