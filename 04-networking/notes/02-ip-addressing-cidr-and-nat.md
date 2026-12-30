# 02 - IP Addressing, CIDR Subnetting & NAT

## Key Concepts

### IPv4 vs. IPv6
- **IPv4:** **32-bit** logical address written as four **8-bit octets** in dotted-decimal (`192.168.1.1`). Because $2^{32} \approx 4.3\text{ billion}$ addresses, public IPv4 exhaustion drove widespread use of Private IPs (RFC 1918: `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`), NAT, and IPv6 adoption.
- **IPv6:** **128-bit** address written as eight groups of four hexadecimal digits separated by colons (`2001:0db8:85a3::8a2e:0370:7334`), providing a virtually inexhaustible address space ($2^{128}$) and simplified auto-configuration.

### Binary Conversion Rule (Always 8 Bits per Octet)
Every IPv4 octet represents **8 bits** (`128 | 64 | 32 | 16 | 8 | 4 | 2 | 1`). Always pad leading zeros to keep each octet strictly 8 bits wide:
- `192` → `11000000` (`128 + 64`)
- `168` → `10101000` (`128 + 32 + 8`)
- `1`   → `00000001` (`1`)
- `1`   → `00000001` (`1`)
- Full 32-bit `192.168.1.1` → `11000000.10101000.00000001.00000001`

### CIDR & The 3-Step Subnetting Formula
**CIDR (Classless Inter-Domain Routing)** replaces rigid legacy IP classes with a `/prefix` indicating how many of the 32 bits belong to the **Network portion**:
- `192.168.0.0/16` → First **16 bits** (`192.168.x.x`) = Network; last **16 bits** = Hosts.
- `192.168.1.0/24` → First **24 bits** (`192.168.1.x`) = Network; last **8 bits** = Hosts.

**3-Step Subnet Calculation:**
1. **Host Bits Remaining:** $\text{Host Bits} = 32 - \text{Prefix}$
2. **Total IP Addresses:** $\text{Total IPs} = 2^{\text{Host Bits}}$
3. **Usable Host IPs:**
   - **Standard Networking (`Total - 2`):** Subtract **Network ID** (first IP) and **Broadcast Address** (last IP).
   - **AWS VPC Subnets (`Total - 5`):** AWS reserves **5 IPs** per subnet:
     - `.0` — Network address
     - `.1` — AWS VPC Router
     - `.2` — AWS DNS Server
     - `.3` — Reserved by AWS for future use
     - Last IP — Network broadcast address

| CIDR Block | Netmask | Host Bits (`32 - N`) | Total IPs ($2^h$) | Standard Usable (`-2`) | AWS VPC Usable (`-5`) | First–Last Usable (Standard) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `10.0.0.0/16` | `255.255.0.0` | `16` | `65,536` | `65,534` | `65,531` | `10.0.0.1` – `10.0.255.254` |
| `192.168.1.0/24` | `255.255.255.0` | `8` | `256` | `254` | `251` | `192.168.1.1` – `192.168.1.254` |
| `192.168.1.0/26` | `255.255.255.192` | `6` | `64` | `62` | `59` | `192.168.1.1` – `192.168.1.62` |
| `10.0.1.0/28` | `255.255.255.240` | `4` | `16` | `14` | `11` | `10.0.1.1` – `10.0.1.14` |

### NAT (Network Address Translation)
Translates internal **Private IPs** to routable **Public IPs** at the router/gateway boundary, conserving IPv4 space and shielding internal hosts from direct inbound internet exposure.

| NAT Type | Mechanism | Typical Use Case |
| :--- | :--- | :--- |
| **Static NAT** | `1:1` fixed mapping between one Private IP and one Public IP | Public-facing server (e.g., an AWS Elastic IP mapped to an EC2 private NIC) |
| **Dynamic NAT** | Maps internal Private IPs to an available address from a shared **pool** of Public IPs | Enterprise egress pools where public IPs rotate back when sessions close |
| **PAT (Port Address Translation)** | Maps **many** Private IPs onto a **single** Public IP using unique ephemeral port numbers (NAT Overload) | Home routers and **AWS NAT Gateways** allowing private subnets to download updates |

## Commands

- `ip -c addr` - Display local IPv4/IPv6 addresses and CIDR prefixes (`/24`, `/20`, etc.) with color highlighting
- `curl -s ifconfig.me` - Check the outbound public IPv4 address seen by external servers (post-NAT)
- `hostname -I` - Print the host's internal/private IP addresses

## Examples

```bash
# Compare an EC2 instance's private VPC IP against its NAT-translated public IPv4
hostname -I
curl -s https://checkip.amazonaws.com
```

## Operational Takeaway

Getting CIDR sizing right up front avoids painful VPC migrations later: `/28` (`11` usable AWS IPs) fills up fast under autoscaling or Kubernetes Pod networking, whereas `/24` (`251` usable) or `/20` (`4,091` usable) leaves headroom for rolling deployments.
