NetSleuthASM

A high-performance network packet sniffer written entirely in x86-64 Assembly. Think of it as a “Wireshark Lite” built from scratch for maximum speed and minimal overhead.

Overview

NetSleuthASM is my first project in assembly language, created over two weeks as a personal challenge in low-level programming and cybersecurity. It captures raw network packets directly from the network interface, parses them, and displays real-time statistics, including MAC addresses, IP addresses, and port numbers.

This project demonstrates direct hardware interaction, manual packet parsing, and efficient memory usage, providing deep insight into how network communication works at the lowest level.

Features

Raw Packet Capture: Capture Ethernet frames directly from the network interface.

Protocol Parsing: Supports Ethernet → IP → TCP/UDP parsing entirely in assembly.

Real-Time Display: Show key information such as MAC, IP, port, and protocol type.

Statistics: Track counts of TCP, UDP, ICMP, and ARP packets in real-time.

Minimal CPU Usage: Optimized for high performance with low-level assembly instructions.

Data Flow Pipeline
Network Cable → Ethernet Frame → IP Packet → TCP/UDP Segment → Human-readable Display
Raw Bits      → MAC Addresses   → IP Addresses → Port Numbers

Why NetSleuthASM is Impressive

Pure Assembly Implementation: Demonstrates mastery of low-level programming and CPU operations.

Cybersecurity Relevance: Provides detailed network packet inspection capabilities.

Performance Optimized: Manual memory management and register-level operations ensure minimal overhead.

Educational Value: Offers insight into network communication and packet structure from scratch.

Future Enhancements

Packet filtering by protocol, IP, or port.

Hex dump viewer of raw packet data.

Export captured packet statistics to CSV.

Interrupt-driven packet capture for reduced CPU usage.

Optional TCP flow reassembly for reconstructing sessions.

Installation & Usage

Note: NetSleuthASM interacts with low-level network hardware and may require elevated privileges or running inside a VM (DOSBox/QEMU) depending on your system.
