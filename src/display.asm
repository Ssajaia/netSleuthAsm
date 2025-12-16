; NetSleuthASM/src/display.asm

%include "../include/constants.inc"

section .data
    clear_seq    db 27, "[2J", 27, "[H", 0
    stats_fmt    db 10, "Statistics:", 10
                 db "Total Packets: %ld", 10
                 db "TCP Packets:   %ld", 10
                 db "UDP Packets:   %ld", 10
                 db "ICMP Packets:  %ld", 10
                 db "ARP Packets:   %ld", 10
                 db "Other Packets: %ld", 10
                 db "Bytes Received: %ld", 10, 0

section .bss
    stats_buffer resb 512

section .text
    global clear_screen
    global display_stats
    global display_packet

clear_screen:
    push rbp
    mov rbp, rsp

    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, clear_seq
    mov rdx, 7  ; Length of escape sequence
    syscall

    pop rbp
    ret

display_stats:
    push rbp
    mov rbp, rsp
    push r12

    ; Format statistics string
    lea rdi, [stats_buffer]
    mov rsi, stats_fmt
    mov rdx, [statistics + stats.total_packets]
    mov rcx, [statistics + stats.tcp_packets]
    mov r8, [statistics + stats.udp_packets]
    mov r9, [statistics + stats.icmp_packets]

    ; Save registers
    mov r12, [statistics + stats.arp_packets]
    mov rax, [statistics + stats.other_packets]
    mov r10, [statistics + stats.bytes_received]

    ; In real code, would use printf or manual conversion
    ; This is simplified

    ; Display
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, stats_buffer
    ; Calculate length here

    pop r12
    pop rbp
    ret

display_packet:
    ; Display individual packet info
    ; Would be called from parse_packet
    ret
