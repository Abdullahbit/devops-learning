# 03 - DNS Hierarchy, Records & Resolution

## Key Concepts

### Registrar vs. DNS Hosting Provider
- **Domain Registrar:** Accredited organization (with TLD registries like Verisign for `.com`) where you purchase and register ownership of a domain name (e.g., Cloudflare Registrar, Namecheap, AWS Route 53 Registrar).
- **DNS Hosting Provider:** Operates the **Authoritative Name Servers** that host your domain's **Zone File** and answer global DNS queries (e.g., Cloudflare DNS, AWS Route 53 Hosted Zones). You can buy a domain at one registrar and delegate its `NS` records to a different DNS host.

### Core DNS Components & Record Types
- **Recursive Resolver:** Intermediary server (ISP, Cloudflare `1.1.1.1`, Google `8.8.8.8`) that caches answers by `TTL` and walks the DNS hierarchy on a client's behalf when a domain isn't cached.
- **Authoritative Name Server:** Holds the actual **Zone File** for a domain and returns the definitive IP or record answer.
- **TTL (Time to Live):** Seconds a resolver may cache a DNS record before re-querying the authoritative server (lower TTLs like `60s–300s` speed up cutovers; higher TTLs reduce lookup latency).

| Record | Maps From → To | Purpose & Production Rules |
| :--- | :--- | :--- |
| **`A`** | Domain → **IPv4** (`203.0.113.10`) | Points a root domain (`@`) or subdomain directly to an IPv4 address |
| **`AAAA`** | Domain → **IPv6** (`2001:db8::1`) | Points a domain or subdomain to a 128-bit IPv6 address |
| **`CNAME`** | Subdomain → **Domain Name** | Aliases one hostname (`www.example.com`) to another (`example.com`). **Never points to an IP**, and standard `CNAME` **cannot be placed on a root/apex domain** (use Route 53 `ALIAS` or Cloudflare CNAME Flattening at apex) |
| **`NS`** | Zone → **Name Servers** | Delegates authoritative DNS control for a domain or subdomain |
| **`MX`** | Domain → **Mail Servers** | Directs inbound email delivery with priority weights |
| **`TXT`** | Domain → **Arbitrary Text** | Domain ownership verification, email security (`SPF`, `DKIM`, `DMARC`), and ACME TLS challenges |

### Step-by-Step DNS Resolution Flow
When a client requests `nginx.example.com`:
1. **Local Check (Browser/OS Cache & `/etc/hosts`):** Before sending any network packet, the OS checks `/etc/hosts` and local DNS cache. If matched, resolution finishes immediately.
2. **Recursive DNS Resolver (`1.1.1.1` / `8.8.8.8` / ISP):** Client queries the recursive resolver. If the record is valid in cache (`TTL > 0`), it returns immediately.
3. **Root Name Server (`.`):** On a cache miss, the resolver queries a Root server, which responds with a referral to the `.com` TLD servers.
4. **TLD Name Server (`.com`):** Resolver queries the `.com` TLD server, which returns the `NS` records pointing to `example.com`'s Authoritative Name Servers.
5. **Authoritative Name Server:** Resolver queries `example.com`'s authoritative server, which reads the Zone File and returns the `A` record IPv4 address.
6. **Caching & Connection:** Resolver caches the IP for the duration of the `TTL` and hands it back to the client so the browser can open a TCP connection.

### Local Override with `/etc/hosts`
Maps IP addresses to hostnames locally on a machine, bypassing public DNS queries. Ideal for testing a new NGINX virtual host or migration before switching live public DNS records.

## Commands

- `dig <domain>` - **Domain Information Groper**: detailed DNS query showing flags, status (`NOERROR` / `NXDOMAIN`), TTL remaining, answer section, and query latency
- `dig +short <domain>` - Print only the resolved IP or CNAME chain cleanly for scripts
- `dig +trace <domain>` - Walk the entire resolution chain live from Root (`.`) → TLD → Authoritative Name Server
- `dig @1.1.1.1 <domain> NS` - Query a specific DNS resolver (`1.1.1.1`) directly for a domain's `NS` (or `A`, `TXT`, `MX`) records
- `nslookup <domain>` - Quick cross-platform DNS lookup utility

## Examples

```bash
# Trace the full Root -> TLD -> Authoritative delegation path
dig +trace example.com

# Verify an A record directly against Cloudflare's resolver (bypassing stale local ISP cache)
dig @1.1.1.1 nginx.example.com A +noall +answer

# Local testing override in /etc/hosts before DNS cutover
# 127.0.0.1   local-test.example.com
curl --resolve nginx.example.com:80:203.0.113.10 -I http://nginx.example.com
```

## Operational Takeaway

"It's always DNS" usually comes down to one of three things: stale `TTL` cache on an ISP resolver (bypass with `dig @1.1.1.1`), pointing an `A` record to an ephemeral EC2 IP that changed after Stop/Start, or putting a `CNAME` where an `A`/apex record belongs.
