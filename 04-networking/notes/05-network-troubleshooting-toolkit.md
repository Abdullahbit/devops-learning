# 05 - Network Troubleshooting Toolkit

## Key Concepts

### The Golden Rule: `Connection Timed Out` vs. `Connection Refused`
When testing a TCP service (`curl -v http://<ip>` or `nc -zv <ip> 80`), the exact failure behavior immediately narrows down the root cause:

| Symptom | Speed | Packet-Level Cause | Likely Culprit |
| :--- | :--- | :--- | :--- |
| **`Connection timed out`** | Slow (~15–30s hang) | Outbound `SYN` packet was **silently dropped**; zero response returned | **AWS Security Group** missing port rule, NACL block, missing IGW route, or stale EC2 IP after Stop/Start |
| **`Connection refused`** | Instant (milliseconds) | Packet **reached the host OS**, which saw nothing bound to that port and replied with **TCP `RST`** | **Service (`nginx`) stopped/crashed**, wrong port, or app bound only to `127.0.0.1` instead of `0.0.0.0` |
| **`Could not resolve host`** | Fast | DNS query returned `NXDOMAIN` or timed out reaching resolver | Missing `A`/`CNAME` record, typo in domain, broken `/etc/resolv.conf`, or unpropagated `NS` delegation |

### Layered Bottom-Up Debugging Workflow
Instead of guessing randomly, isolate one layer at a time:
1. **DNS Check:** Does the domain resolve to the *current* EC2 Public IPv4? (`dig +short <domain>`, `nslookup <domain>`)
2. **Local Process & Socket Check (inside the server):** Is the daemon running and bound to `0.0.0.0:<port>` rather than `127.0.0.1:<port>`? (`systemctl status nginx`, `sudo ss -tulpn`, `curl -I http://127.0.0.1`)
3. **Firewall / Security Group Check (from outside):** Can an external client complete a TCP handshake on port `80` or `443`? (`nc -zv <ip> 80`, `curl -Iv http://<ip>`)
4. **Application / HTTP Layer Check:** Are status codes (`200`, `301`, `403`, `502`, `504`) and TLS certificates healthy? (`curl -ILv https://<domain>`, `/var/log/nginx/error.log`)

### Common Cloud & Server Pitfalls
- **Ephemeral EC2 Public IPs:** Stopping and starting an EC2 instance (without an Elastic IP) assigns a brand-new Public IPv4, breaking hardcoded DNS `A` records until updated.
- **ICMP Blocked on Cloud VMs:** `ping` and `traceroute` often time out against AWS EC2 instances simply because Security Groups block ICMP by default—always test the actual **TCP service port** (`curl` / `nc -zv`) instead of assuming a failed `ping` means the server is offline.
- **Loopback Binding (`127.0.0.1` vs. `0.0.0.0`):** An app listening on `127.0.0.1:8080` works via `curl localhost:8080` inside SSH, but refuses all external traffic unless bound to `0.0.0.0` (or fronted by NGINX reverse proxy on `0.0.0.0:80`).

## Commands

- `dig +short <domain>` - Verify exact IP returned by DNS
- `nslookup <domain>` - Quick DNS lookup across Linux, macOS, and Windows
- `ping -c 4 <host>` - Send 4 ICMP Echo probes to test basic Layer 3 reachability (when ICMP is permitted)
- `traceroute <host>` - Inspect intermediate network hops and latency spikes
- `nc -zv -w 5 <host> <port>` - Test raw TCP port connectivity with a 5-second timeout (no HTTP payload)
- `curl -Iv http://<host>` - Fetch HTTP response headers (`-I`) with verbose TCP/TLS connection diagnostics (`-v`)
- `sudo ss -tulpn` - Show all listening TCP/UDP sockets, bound local IPs (`0.0.0.0` vs `127.0.0.1`), and owning PIDs

## Examples

```bash
# 1. Confirm DNS resolves to the expected EC2 Public IPv4
dig @1.1.1.1 +short nginx.example.com

# 2. Inside the EC2 instance: verify NGINX is running and bound to 0.0.0.0:80
sudo systemctl is-active nginx
sudo ss -tulpn | grep ':80'
curl -I http://127.0.0.1

# 3. From your local machine: test external TCP reachability and HTTP headers
nc -zv -w 5 <ec2-public-ip> 80
curl -Iv http://nginx.example.com
```

## Operational Takeaway

Never stop at "the browser won't load." Comparing `curl -I 127.0.0.1` (inside the VM) against `curl -Iv http://<public-ip>` (outside the VM) immediately splits every outage in half: internal service vs. external network/firewall.
