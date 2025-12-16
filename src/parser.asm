; NetSleuthASM/src/parser.asm

%include "../include/constants.inc"
%include "../include/structs.inc"

section .data
    ; Protocol names
    proto_tcp    db "TCP", 0
    proto_udp    db "UDP", 0
    proto_icmp   db "ICMP", 0
    proto_arp    db "ARP", 0
    proto_other  db "OTHER", 0

    ; Display format
    fmt_packet   db " %04ld | %15s | %15s | %-8s | %-8d | %-8d | %-6d ", 10, 0

    unknown_ip   db "N/A", 0
    unknown_port db "0", 0

section .bss
    src_ip_str   resb IP_STR_SIZE
    dst_ip_str   resb IP_STR_SIZE
    proto_buf    resb 10
    output_buf   resb 128

section .text
    global parse_packet

    ; External functions
    extern statistics
    extern update_stats
    extern ip_to_string
    extern ntohs
    extern ntohl

parse_packet:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi  ; packet buffer
    mov r13, rsi  ; packet length

    ; Check minimum packet size
    cmp r13, ETHER_HEADER_SIZE
    jl .done

    ; Get Ethernet type
    movzx eax, word [r12 + ether_header.ether_type]
    mov edi, eax
    call ntohs
    mov r14d, eax  ; Save ethertype

    ; Handle different protocols
    cmp eax, ETHERTYPE_IP
    je .handle_ip

    cmp eax, ETHERTYPE_ARP
    je .handle_arp

    ; Unknown Ethernet type
    mov rdi, 5  ; protocol type 5 = other
    call update_stats
    jmp .done

.handle_arp:
    mov rdi, 4  ; protocol type 4 = ARP
    call update_stats
    jmp .done

.handle_ip:
    ; Check IP packet length
    cmp r13, ETHER_HEADER_SIZE + IP_HEADER_MIN_SIZE
    jl .done

    ; Get IP header pointer
    lea rbx, [r12 + ETHER_HEADER_SIZE]

    ; Get IP protocol
    movzx eax, byte [rbx + ip_header.protocol]
    mov r15b, al  ; Save protocol

    ; Get source IP
    mov edi, [rbx + ip_header.saddr]
    call ntohl
    mov edi, eax
    lea rsi, [src_ip_str]
    call ip_to_string

    ; Get destination IP
    mov edi, [rbx + ip_header.daddr]
    call ntohl
    mov edi, eax
    lea rsi, [dst_ip_str]
    call ip_to_string

    ; Get IP header length
    movzx eax, byte [rbx + ip_header.version_ihl]
    and eax, 0x0F
    shl eax, 2  ; Multiply by 4
    mov r14, rax  ; IP header length

    ; Calculate transport header offset
    lea r15, [rbx + r14]  ; Transport header

    ; Handle transport protocols
    cmp r15b, IPPROTO_TCP
    je .handle_tcp

    cmp r15b, IPPROTO_UDP
    je .handle_udp

    cmp r15b, IPPROTO_ICMP
    je .handle_icmp

    ; Other IP protocol
    mov rdi, 5  ; other
    call update_stats
    jmp .done

.handle_tcp:
    mov rdi, 1  ; TCP
    call update_stats

    ; Check TCP header size
    mov rax, r13
    sub rax, ETHER_HEADER_SIZE
    sub rax, r14  ; Subtract IP header length
    cmp rax, TCP_HEADER_MIN_SIZE
    jl .done

    ; Get TCP ports
    movzx edi, word [r15 + tcp_header.source]
    call ntohs
    push rax  ; Save source port

    movzx edi, word [r15 + tcp_header.dest]
    call ntohs
    push rax  ; Save dest port

    ; Get protocol name
    lea rsi, [proto_tcp]
    jmp .display_info

.handle_udp:
    mov rdi, 2  ; UDP
    call update_stats

    ; Check UDP header size
    cmp r13, ETHER_HEADER_SIZE + r14 + UDP_HEADER_SIZE
    jl .done

    ; Get UDP ports
    movzx edi, word [r15 + udp_header.source]
    call ntohs
    push rax  ; Save source port

    movzx edi, word [r15 + udp_header.dest]
    call ntohs
    push rax  ; Save dest port

    ; Get protocol name
    lea rsi, [proto_udp]
    jmp .display_info

.handle_icmp:
    mov rdi, 3  ; ICMP
    call update_stats

    ; Push dummy ports for ICMP
    push 0  ; dest port
    push 0  ; source port

    ; Get protocol name
    lea rsi, [proto_icmp]
    jmp .display_info

.display_info:
    ; At this point:
    ; rsi = protocol name
    ; Stack has: dest_port, source_port

    ; Get total length from IP header if available
    movzx edi, word [rbx + ip_header.tot_len]
    call ntohs
    mov r8d, eax  ; Packet length

    ; Format output (simplified - would use snprintf in real code)
    ; For now, just update stats
    jmp .cleanup

.cleanup:
    add rsp, 16  ; Clean up ports from stack

.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
