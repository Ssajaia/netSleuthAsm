; NetSleuthASM/src/stats.asm

%include "../include/constants.inc"
%include "../include/structs.inc"

section .data
    stats_header db 10, "======================== STATISTICS ========================", 10, 0
    stats_footer db "===============================================================", 10, 0

    stats_labels:
        db "Total Packets:  ", 0
        db "TCP Packets:    ", 0
        db "UDP Packets:    ", 0
        db "ICMP Packets:   ", 0
        db "ARP Packets:    ", 0
        db "Other Packets:  ", 0
        db "Bytes Received: ", 0
        db "Avg Packet Size:", 0

    newline db 10, 0
    space   db " ", 0
    colon   db ": ", 0

section .bss
    time_buf     resb timespec_size
    start_time   resq 1
    stats_buffer resb STATS_BUF_SIZE

section .text
    global init_stats
    global update_stats
    global display_stats
    global get_current_time

    extern statistics
    extern memset_zero

init_stats:
    push rbp
    mov rbp, rsp

    ; Zero out statistics
    lea rdi, [rel statistics]
    mov rsi, STATS_SIZE
    call memset_zero

    ; Get start time
    call get_current_time
    mov [rel start_time], rax

    pop rbp
    ret

; Update statistics
; rdi = protocol type (1=TCP, 2=UDP, 3=ICMP, 4=ARP, 5=Other)
update_stats:
    push rbp
    mov rbp, rsp

    cmp rdi, 1
    je .tcp
    cmp rdi, 2
    je .udp
    cmp rdi, 3
    je .icmp
    cmp rdi, 4
    je .arp
    jmp .other

.tcp:
    inc qword [rel statistics + stats.tcp_packets]
    jmp .done

.udp:
    inc qword [rel statistics + stats.udp_packets]
    jmp .done

.icmp:
    inc qword [rel statistics + stats.icmp_packets]
    jmp .done

.arp:
    inc qword [rel statistics + stats.arp_packets]
    jmp .done

.other:
    inc qword [rel statistics + stats.other_packets]

.done:
    pop rbp
    ret

; Display statistics
display_stats:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15

    ; Display header
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel stats_header]
    mov rdx, 62
    syscall

    ; Display total packets
    mov r12, [rel statistics + stats.total_packets]
    lea rsi, [rel stats_labels]
    call display_stat_line

    ; Display TCP packets
    mov r12, [rel statistics + stats.tcp_packets]
    lea rsi, [rel stats_labels + 16]
    call display_stat_line

    ; Display UDP packets
    mov r12, [rel statistics + stats.udp_packets]
    lea rsi, [rel stats_labels + 32]
    call display_stat_line

    ; Display ICMP packets
    mov r12, [rel statistics + stats.icmp_packets]
    lea rsi, [rel stats_labels + 48]
    call display_stat_line

    ; Display ARP packets
    mov r12, [rel statistics + stats.arp_packets]
    lea rsi, [rel stats_labels + 64]
    call display_stat_line

    ; Display other packets
    mov r12, [rel statistics + stats.other_packets]
    lea rsi, [rel stats_labels + 80]
    call display_stat_line

    ; Display bytes received
    mov r12, [rel statistics + stats.bytes_received]
    lea rsi, [rel stats_labels + 96]
    call display_stat_line

    ; Display average packet size
    mov rax, [rel statistics + stats.bytes_received]
    mov rbx, [rel statistics + stats.total_packets]
    test rbx, rbx
    jz .zero_avg
    xor rdx, rdx
    div rbx
    mov r12, rax
    jmp .display_avg

.zero_avg:
    xor r12, r12

.display_avg:
    lea rsi, [rel stats_labels + 112]
    call display_stat_line

    ; Display footer
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel stats_footer]
    mov rdx, 65
    syscall

    ; Add newline
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel newline]
    mov rdx, 1
    syscall

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; Display single statistic line
; r12 = value, rsi = label
display_stat_line:
    push rbp
    mov rbp, rsp

    ; Write label
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rdx, 16  ; All labels are 16 chars
    syscall

    ; Write colon
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel colon]
    mov rdx, 2
    syscall

    ; Convert number to string
    lea rdi, [rel stats_buffer]
    mov rax, r12
    call qword_to_string

    ; Write number
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel stats_buffer]
    mov rdx, rcx  ; Length returned by qword_to_string
    syscall

    ; Write newline
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel newline]
    mov rdx, 1
    syscall

    pop rbp
    ret

; Convert qword to decimal string
; rax = number, rdi = buffer
; Returns: rcx = string length
qword_to_string:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov rbx, rdi        ; Save buffer pointer
    add rbx, 31         ; Start from end (32 chars max)
    mov byte [rbx], 0   ; Null terminate
    dec rbx

    mov r12, 10         ; Divisor

    test rax, rax
    jnz .convert

    ; Special case for 0
    mov byte [rbx], '0'
    dec rbx
    jmp .done

.convert:
    xor rdx, rdx
    div r12
    add dl, '0'
    mov [rbx], dl
    dec rbx
    test rax, rax
    jnz .convert

.done:
    inc rbx
    mov rcx, 31
    sub rcx, rbx
    inc rcx  ; Include null terminator

    ; Move string to beginning of buffer
    mov rsi, rbx
    mov rdi, [rbp - 16]  ; Original buffer
    rep movsb

    mov rcx, [rbp - 16]
    sub rcx, rdi
    neg rcx  ; Calculate length

    pop r12
    pop rbx
    pop rbp
    ret

; Get current time in seconds
; Returns: rax = seconds since epoch
get_current_time:
    push rbp
    mov rbp, rsp

    mov rax, SYS_CLOCK_GETTIME
    mov rdi, CLOCK_REALTIME
    lea rsi, [rel time_buf]
    syscall

    mov rax, [rel time_buf + timespec.tv_sec]

    pop rbp
    ret
