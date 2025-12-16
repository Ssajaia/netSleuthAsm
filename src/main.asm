; NetSleuthASM/src/main.asm

%include "../include/constants.inc"
%include "../include/structs.inc"
%include "../include/macros.inc"

section .data
    ; Messages
    banner      db "NetSleuthASM v0.1 - Network Packet Sniffer", 10
                db "Press Ctrl+C to exit", 10, 10, 0
    banner_len  equ $-banner

    error_socket db "Failed to create socket", 10, 0
    error_bind   db "Failed to bind socket", 10, 0

    ; Display headers
    header      db " No. |    Source IP    |   Dest. IP     | Protocol | Src Port | Dst Port | Length ", 10
                db "-----|-----------------|----------------|----------|----------|----------|--------", 10, 0
    header_len  equ $-header

    newline     db 10, 0

section .bss
    ; Global variables accessible from other modules
    global sockfd
    global statistics
    global packet_buffer
    global packet_len

    sockfd          resq 1
    statistics      resb STATS_SIZE
    packet_buffer   resb MAX_PACKET_SIZE
    packet_len      resq 1
    display_counter resq 1

section .text
    global _start

    ; External functions
    extern init_capture
    extern capture_packet
    extern parse_packet
    extern display_stats
    extern init_stats
    extern htons

_start:
    ; Initialize statistics
    call init_stats

    ; Initialize packet capture
    call init_capture
    cmp rax, 0
    jl .error_socket_init

    ; Display banner
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, banner
    mov rdx, banner_len
    syscall

    ; Display table header
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, header
    mov rdx, header_len
    syscall

    ; Main capture loop
.main_loop:
    ; Capture a packet
    mov rdi, [sockfd]
    lea rsi, [packet_buffer]
    mov rdx, MAX_PACKET_SIZE
    call capture_packet

    cmp rax, 0
    jle .main_loop  ; No packet or error

    mov [packet_len], rax

    ; Update total bytes received
    add qword [statistics + stats.bytes_received], rax

    ; Parse the packet
    lea rdi, [packet_buffer]
    mov rsi, rax
    call parse_packet

    ; Update total packets counter
    inc qword [statistics + stats.total_packets]

    ; Check if we should display stats
    inc qword [display_counter]
    cmp qword [display_counter], 20
    jl .main_loop

    ; Display statistics every 20 packets
    call display_stats
    mov qword [display_counter], 0
    jmp .main_loop

.error_socket_init:
    ; Display error and exit
    mov rax, SYS_WRITE
    mov rdi, 2  ; stderr
    mov rsi, error_socket
    mov rdx, 22
    syscall

    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

; Clean exit on Ctrl+C would need signal handling
; For now, just infinite loop
