; NetSleuthASM/include/constants.inc

; System call numbers for x86-64 Linux
SYS_EXIT        equ 60
SYS_READ        equ 0
SYS_WRITE       equ 1
SYS_OPEN        equ 2
SYS_CLOSE       equ 3
SYS_SOCKET      equ 41
SYS_BIND        equ 49
SYS_SETSOCKOPT  equ 54
SYS_RECVFROM    equ 45
SYS_IOCTL       equ 16
SYS_SELECT      equ 23
SYS_CLOCK_GETTIME equ 228

; Socket constants
AF_PACKET       equ 17      ; Packet family
SOCK_RAW        equ 3       ; Raw socket
ETH_P_ALL       equ 0x0003  ; All Ethernet protocols
SOL_SOCKET      equ 1
SO_REUSEADDR    equ 2
SO_BINDTODEVICE equ 25

; Protocol numbers
ETHERTYPE_IP    equ 0x0800
ETHERTYPE_ARP   equ 0x0806
ETHERTYPE_IPV6  equ 0x86DD

IPPROTO_TCP     equ 6
IPPROTO_UDP     equ 17
IPPROTO_ICMP    equ 1

; Display constants
SCREEN_WIDTH    equ 80
DISPLAY_ROWS    equ 24

; Time constants
CLOCK_REALTIME  equ 0

; Error codes
EINVAL          equ 22
ENOMEM          equ 12

; Buffer sizes
MAX_PACKET_SIZE equ 65536
STATS_BUF_SIZE  equ 512
IP_STR_SIZE     equ 16
MAC_STR_SIZE    equ 18
