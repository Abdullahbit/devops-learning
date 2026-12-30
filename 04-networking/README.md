# 04 - Networking & Cloud DNS

Hands-on networking engineering notes, CIDR/VPC reference guides, troubleshooting workflows, and a live cloud deployment wiring a custom domain (`abzbit.uk`) through Cloudflare Authoritative DNS and AWS Security Groups to NGINX on Ubuntu EC2.

## Completed Notes

- [01 - OSI Model, TCP/IP & Transport Protocols](./notes/01-osi-tcpip-and-protocols.md)
- [02 - IP Addressing, CIDR Subnetting & NAT](./notes/02-ip-addressing-cidr-and-nat.md)
- [03 - DNS Hierarchy, Records & Resolution](./notes/03-dns-hierarchy-and-resolution.md)
- [04 - Routing Protocols & Cloud-Native VPC Networking](./notes/04-routing-and-cloud-vpcs.md)
- [05 - Network Troubleshooting Toolkit](./notes/05-network-troubleshooting-toolkit.md)

## Completed Projects & Troubleshooting Logs

- [Project: Custom Domain, Cloudflare DNS & NGINX on AWS EC2 (`abzbit.uk`)](./projects/domain-ec2-nginx-dns/README.md) — End-to-end architecture diagram, Cloudflare `A` + `CNAME` setup, AWS Security Group configuration, CLI verification (`nslookup`, `ss -tulpn`, `curl.exe -Iv`), and sanitized screenshots
- [Mistakes & Lessons Learned](./labs/LESSONS_LEARNED.md) — Raw debugging log covering `Connection timed out` vs. `Connection refused`, PowerShell `curl` aliasing, subdomain `NXDOMAIN` vs. `CNAME`, ephemeral EC2 IPs, and AWS Console screenshot hygiene

## Folder Structure

```text
04-networking/
├── notes/       # 5 modular technical guides (OSI/TCP, CIDR/NAT, DNS, Routing/VPC, Debugging)
├── labs/        # Hands-on troubleshooting takeaways (LESSONS_LEARNED.md)
└── projects/    # Live AWS EC2 + NGINX + Cloudflare DNS runbook & sanitized screenshots
```

## Key Skills Practiced

- **Protocol & Packet Analysis:** Mapping traffic across OSI/TCP-IP layers, Switch (L2) vs. Router (L3) vs. Stateful Security Groups (L3/L4), and TCP 3-way handshakes vs. UDP
- **CIDR & Cloud VPC Sizing:** Binary octet conversion, the 3-step subnetting formula ($2^{32-N}$), standard (`-2`) vs. AWS VPC (`-5`) usable IP reservations, and Static/Dynamic NAT & PAT
- **Authoritative DNS Architecture:** Registrar vs. DNS hosting, `NS` delegation, `A` vs. `CNAME` single-point-of-update patterns, TTL caching, and Cloudflare `DNS only` vs. `Proxied` edge modes
- **Layered Linux & Cloud Debugging:** Isolating DNS (`dig`, `nslookup`), firewall drops vs. OS resets (`timed out` vs. `refused`), local socket bindings (`ss -tulpn`), and HTTP headers (`curl -Iv`)

## Quick Reference Commands

```bash
nslookup -type=NS <domain>         # Verify authoritative nameserver delegation
dig @1.1.1.1 +short <domain>       # Query Cloudflare resolver directly (bypass stale ISP cache)
dig +trace <domain>                # Trace Root (.) -> TLD -> Authoritative DNS chain
sudo ss -tulpn | grep ':80'        # Confirm daemon PID and 0.0.0.0:80 socket binding inside Linux
nc -zv -w 5 <host> 80              # Test raw TCP port 80 when cloud firewalls block ICMP ping
curl -Iv http://<domain>           # Inspect TCP handshake + Layer 7 HTTP response headers
```
