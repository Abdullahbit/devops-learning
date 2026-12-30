# 01 - OSI Model, TCP/IP & Transport Protocols

## Key Concepts

### Why Networking Matters in DevOps
- **Service-to-Service Communication:** Connecting local workstations, cloud VMs (`ssh`), microservices, and databases reliably across network boundaries.
- **Deployment & Traffic Exposure:** Routing external user traffic safely through DNS, load balancers, reverse proxies, and TLS termination into production services.
- **Observability & Incident Response:** Isolating whether an outage stems from DNS, firewall rules, routing tables, port bindings, or application crashes.
- **Performance & Scalability:** Reducing latency, avoiding port exhaustion, and designing network topologies that scale horizontally.

### Core Network Devices & Their OSI Layers

| Component | OSI Layer | Address Used | Role |
| :--- | :--- | :--- | :--- |
| **Cables / NIC / Hub** | **Layer 1 (Physical)** | None (raw bits) | Transmits electrical, optical, or radio signals across physical media |
| **Switch** | **Layer 2 (Data Link)** | **MAC Address** (48-bit hex) | Forwards Ethernet frames between nodes inside the **same LAN** |
| **Router** | **Layer 3 (Network)** | **IP Address** (IPv4 / IPv6) | Routes packets **between different networks** using routing tables |
| **Firewall / Security Group** | **Layers 3–4 (up to L7)** | IP + Port + Protocol | Filters inbound/outbound traffic based on explicit allow/deny rules |

### Ports & Transport Protocols: TCP vs. UDP
- **Ports:** Logical OS endpoints (`0–65535`) that direct incoming packets on an IP address to the right process (like apartment numbers inside a building). Common ports: `22` (SSH), `53` (DNS), `80` (HTTP), `443` (HTTPS), `5432` (PostgreSQL), `6379` (Redis).
- **Protocols:** Agreed rules governing data structure and transmission semantics.

| Feature | TCP (Transmission Control Protocol) | UDP (User Datagram Protocol) |
| :--- | :--- | :--- |
| **Connection Setup** | Connection-oriented (**3-way handshake**: `SYN` → `SYN-ACK` → `ACK`) | Connectionless (fires datagrams immediately, zero handshake) |
| **Reliability & Ordering** | Guaranteed delivery, packet ordering, acknowledgements & retransmission | Best-effort delivery; lost or out-of-order packets are not retransmitted |
| **Overhead & Speed** | Higher header/state overhead, flow & congestion control | Minimal overhead, lowest latency |
| **Production Use Cases** | HTTP/HTTPS, SSH, database connections, file transfers | DNS queries (`53/udp`), live video/audio streaming, gaming, WireGuard VPN |

### OSI Model (7 Layers) vs. TCP/IP Model (4 Layers)
The **OSI Model** decouples hardware from software so any layer can evolve independently; the **TCP/IP Model** is the condensed 4-layer architecture the real internet runs on.

| OSI Layer | Unit (PDU) | Responsibility | TCP/IP Equivalent |
| :--- | :--- | :--- | :--- |
| **7. Application** | Data | Network protocols directly consumed by apps (`HTTP`, `SMTP`, `SSH`, `FTP`) | **1. Application** *(L5–L7 combined)* |
| **6. Presentation** | Data | Serialization, encoding, compression, encryption (`JSON`, `TLS` ciphering) | **1. Application** |
| **5. Session** | Data | Opening, maintaining, and tearing down sessions/TLS state | **1. Application** |
| **4. Transport** | **Segment** / Datagram | End-to-end app delivery via ports, segmentation, reliability (`TCP`, `UDP`) | **2. Transport** |
| **3. Network** | **Packet** | Logical IP addressing and cross-network routing (`IP`, `ICMP`) | **3. Internet** |
| **2. Data Link** | **Frame** | Node-to-node local transfer via MAC addresses and frame error detection (FCS) | **4. Network Access** *(L1–L2 combined)* |
| **1. Physical** | **Bits** | Raw bit streams over copper, fiber optics, or Wi-Fi radio waves | **4. Network Access** |

### Packet Journey Walkthrough: Sending an HTTPS `POST` Request
1. **L7 (Application):** Constructs the HTTP `POST` request headers and JSON payload.
2. **L6 (Presentation):** Serializes JSON into a byte stream and encrypts data for TLS transport.
3. **L5 (Session):** Establishes and tracks the authenticated TLS session lifecycle.
4. **L4 (Transport):** Targets destination port `443`, completes the TCP 3-way handshake, and splits data into **TCP Segments**.
5. **L3 (Network):** Wraps segments into **IP Packets** stamped with Source IP and Destination IP for inter-network routing.
6. **L2 (Data Link):** Encapsulates packets into **Frames** stamped with Source MAC and next-hop Router Destination MAC.
7. **L1 (Physical):** Transmits raw `0` and `1` bits across the physical wire or Wi-Fi interface.

## Commands

- `ip link show` - Inspect Layer 2 network interfaces and their 48-bit MAC addresses
- `ss -tuln` - List active TCP (`-t`) and UDP (`-u`) listening (`-l`) numeric ports (`-n`) on Linux
- `curl -v https://example.com` - Observe TCP connection, TLS handshake, and Layer 7 HTTP headers in one trace

## Examples

```bash
# Inspect MAC addresses (L2) and IP addresses (L3) on an Ubuntu server
ip addr show

# Check whether TCP port 80 or 443 is actively listening (L4)
sudo ss -tulpn | grep -E ':80|:443'
```

## Operational Takeaway

Mapping failures to the right layer prevents wasted debugging: if `ping` works (L3) but `curl` fails, stop checking routes and start inspecting L4 ports/firewalls (`ss -tulpn`, Security Groups) and L7 application logs.
