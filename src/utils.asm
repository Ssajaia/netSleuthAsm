; NetSleuthASM/src/utils.asm

%include "../include/constants.inc"

section .data
    hex_digits db "0123456789ABCDEF"
    dec_buffer times 4 db 0

section .text
    global htons
    global htonl
    global ntohs
    global ntohl
    global ip_to_string
    global mac_to_string
    global byte_to_hex
    global memcpy
    global memset_zero

    ; Simple byte swap for 16-bit
htons:
ntohs:
    push rbp
    mov rbp, rsp
    mov ax, di
    xchg al, ah
    pop rbp
    ret

    ; Byte swap for 32-bit
htonl:
ntohl:
    push rbp
    mov rbp, rsp
    mov eax, edi
    bswap eax
    pop rbp
    ret

; Convert IP address to string
; edi = IP address (host byte order), rsi = buffer
ip_to_string:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    mov r12, rdi        ; IP address
    mov r13, rsi        ; Buffer

    ; First octet
    mov eax, r12d
    and eax, 0xFF
    call byte_to_decimal
    mov byte [r13 + 0], '.'

    ; Second octet
    mov eax, r12d
    shr eax, 8
    and eax, 0xFF
    lea rdi, [r13 + 1]
    call byte_to_decimal
    mov byte [r13 + 4], '.'

    ; Third octet
    mov eax, r12d
    shr eax, 16
    and eax, 0xFF
    lea rdi, [r13 + 5]
    call byte_to_decimal
    mov byte [r13 + 8], '.'

    ; Fourth octet
    mov eax, r12d
    shr eax, 24
    and eax, 0xFF
    lea rdi, [r13 + 9]
    call byte_to_decimal

    ; Null terminate
    mov byte [r13 + 12], 0

    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Convert byte to decimal at position
; eax = byte, rdi = buffer position
byte_to_decimal:
    push rbp
    mov rbp, rsp

    ; Handle hundreds
    mov bl, 100
    div bl          ; al = hundreds, ah = remainder
    add al, '0'
    mov [rdi], al

    ; Handle tens
    mov al, ah
    xor ah, ah
    mov bl, 10
    div bl          ; al = tens, ah = ones
    add al, '0'
    mov [rdi + 1], al

    ; Handle ones
    add ah, '0'
    mov [rdi + 2], ah

    pop rbp
    ret

; Convert MAC address to string
; rdi = pointer to 6-byte MAC, rsi = buffer
mac_to_string:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    mov r12, rdi        ; MAC pointer
    mov r13, rsi        ; Buffer

    mov rbx, hex_digits

    ; Process each byte
    mov ecx, 6
.mac_loop:
    mov al, [r12]

    ; High nibble
    mov dl, al
    shr dl, 4
    mov dl, [rbx + rdx]
    mov [r13], dl
    inc r13

    ; Low nibble
    mov dl, al
    and dl, 0x0F
    mov dl, [rbx + rdx]
    mov [r13], dl
    inc r13

    ; Add colon if not last byte
    cmp ecx, 1
    je .no_colon
    mov byte [r13], ':'
    inc r13

.no_colon:
    inc r12
    loop .mac_loop

    ; Null terminate
    mov byte [r13], 0

    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Convert byte to hex string
; al = byte, rdi = buffer (must have 2 bytes space)
byte_to_hex:
    push rbp
    mov rbp, rsp
    push rbx

    mov rbx, hex_digits
    mov ah, al

    ; High nibble
    shr al, 4
    mov al, [rbx + rax]
    mov [rdi], al

    ; Low nibble
    mov al, ah
    and al, 0x0F
    mov al, [rbx + rax]
    mov [rdi + 1], al

    pop rbx
    pop rbp
    ret

; Memory copy
; rdi = dest, rsi = src, rdx = count
memcpy:
    push rbp
    mov rbp, rsp

    mov rcx, rdx
    cld
    rep movsb

    pop rbp
    ret

; Zero memory
; rdi = dest, rsi = count
memset_zero:
    push rbp
    mov rbp, rsp

    mov rcx, rsi
    xor rax, rax
    cld
    rep stosb

    pop rbp
    ret
