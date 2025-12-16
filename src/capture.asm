; NetSleuthASM/src/capture.asm

%include "../include/constants.inc"
%include "../include/structs.inc"

section .data
    ; Network interface request structure
    ifreq:
        .ifr_name:      db "eth0", 0
                        times 16-4 db 0
        .ifr_flags:     dq 0
        .ifr_data:      dq 0

    ; Socket address for AF_PACKET
    sockaddr_ll:
        .sll_family:    dw AF_PACKET
        .sll_protocol:  dw 0  ; Will be set to ETH_P_ALL
        .sll_ifindex:   dd 0
        .sll_hatype:    dw 1
        .sll_pkttype:   db 0
        .sll_halen:     db 6
        .sll_addr:      times 8 db 0

section .text
    global init_capture
    global capture_packet

    extern htons

init_capture:
    push rbp
    mov rbp, rsp

    ; Create raw socket
    mov rax, SYS_SOCKET
    mov rdi, AF_PACKET
    mov rsi, SOCK_RAW
    mov rdx, ETH_P_ALL  ; Already in host byte order for socket()
    syscall

    cmp rax, 0
    jl .error

    mov [rel sockfd], rax

    ; Set socket options - reuse address
    push rax
    mov rax, SYS_SETSOCKOPT
    mov rdi, [rel sockfd]
    mov rsi, SOL_SOCKET
    mov rdx, SO_REUSEADDR
    lea r10, [rel reuse]
    mov r8, 4
    syscall
    pop rax

    ; Prepare socket address
    ; Convert ETH_P_ALL to network byte order for binding
    mov edi, ETH_P_ALL
    call htons
    mov [rel sockaddr_ll + 2], ax  ; sll_protocol

    ; Bind socket
    mov rax, SYS_BIND
    mov rdi, [rel sockfd]
    lea rsi, [rel sockaddr_ll]
    mov rdx, 20  ; sizeof(sockaddr_ll) for binding
    syscall

    cmp rax, 0
    jl .error_bind

    ; Success
    xor eax, eax
    jmp .done

.error_bind:
    ; Close socket
    mov rax, SYS_CLOSE
    mov rdi, [rel sockfd]
    syscall

.error:
    mov rax, -1

.done:
    pop rbp
    ret

; Capture single packet
; rdi = socket fd, rsi = buffer, rdx = buffer size
; Returns: rax = bytes received or -1 on error
capture_packet:
    push rbp
    mov rbp, rsp

    ; Save parameters
    mov r10, rdi  ; socket fd
    mov r11, rsi  ; buffer
    mov r12, rdx  ; buffer size

.receive:
    mov rax, SYS_RECVFROM
    mov rdi, r10       ; socket fd
    mov rsi, r11       ; buffer
    mov rdx, r12       ; buffer size
    mov r10, 0         ; flags
    xor r8, r8         ; src_addr (NULL)
    xor r9, r9         ; addrlen (NULL)
    syscall

    ; rax = bytes received, negative = error

    pop rbp
    ret

section .data
    reuse dd 1
