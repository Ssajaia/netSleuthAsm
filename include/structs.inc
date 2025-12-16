; NetSleuthASM/include/structs.inc

; Ethernet header structure
struc ether_header
    .dst_mac:      resb 6
    .src_mac:      resb 6
    .ether_type:   resw 1
endstruc

ETHER_HEADER_SIZE equ 14

; IP header structure
struc ip_header
    .version_ihl:  resb 1
    .tos:          resb 1
    .tot_len:      resw 1
    .id:           resw 1
    .frag_off:     resw 1
    .ttl:          resb 1
    .protocol:     resb 1
    .check:        resw 1
    .saddr:        resd 1
    .daddr:        resd 1
endstruc

IP_HEADER_MIN_SIZE equ 20

; TCP header structure
struc tcp_header
    .source:       resw 1
    .dest:         resw 1
    .seq:          resd 1
    .ack_seq:      resd 1
    .doff_res_flags: resw 1
    .window:       resw 1
    .check:        resw 1
    .urg_ptr:      resw 1
endstruc

TCP_HEADER_MIN_SIZE equ 20

; UDP header structure
struc udp_header
    .source:       resw 1
    .dest:         resw 1
    .len:          resw 1
    .check:        resw 1
endstruc

UDP_HEADER_SIZE equ 8

; Statistics structure
struc stats
    .total_packets:    resq 1
    .tcp_packets:      resq 1
    .udp_packets:      resq 1
    .icmp_packets:     resq 1
    .arp_packets:      resq 1
    .other_packets:    resq 1
    .bytes_received:   resq 1
endstruc

STATS_SIZE equ 56  ; 7 qwords * 8 bytes

; Time structure for clock_gettime
struc timespec
    .tv_sec:   resq 1
    .tv_nsec:  resq 1
endstruc
