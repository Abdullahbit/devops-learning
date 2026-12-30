# Custom Domain, Cloudflare DNS & NGINX on AWS EC2

End-to-end cloud networking deployment connecting a registered custom domain (`abzbit.uk`) through **Cloudflare Authoritative DNS** (`A` + `CNAME` records) and an **AWS Security Group** stateful firewall to an **NGINX (`1.28.3`)** web server running on **Ubuntu EC2 (`t3.micro`)**.

---

## Architecture & Packet Flow

```mermaid
flowchart LR
    Client["Client (Browser / curl)"] -->|"1. DNS Query (abzbit.uk / nginx.abzbit.uk)"| Resolver["Recursive Resolver (ISP / 1.1.1.1)"]
    Resolver -->|"2. NS Delegation (.uk TLD)"| CF["Cloudflare Authoritative DNS<br/>eva.ns & rajeev.ns.cloudflare.com"]
    CF -->|"3a. CNAME -> A (13.60.205.25)"| Resolver
    Resolver -->|"3b. Cached Answer"| Client
    Client -->|"4. HTTP GET/HEAD (TCP Port 80)"| SG["AWS Security Group<br/>80/tcp: 0.0.0.0/0 | 22/tcp: My IP /32"]
    SG -->|"5. Allowed Inbound SYN"| EC2["AWS EC2 Ubuntu (t3.micro)<br/>NGINX listening on 0.0.0.0:80"]
```

### Design Choices
- **Cloudflare Authoritative DNS (`$0/mo`):** Avoids recurring AWS Route 53 Hosted Zone charges while providing instant propagation and optional Anycast DDoS/TLS edge proxying.
- **Single-Point-of-Update DNS Pattern (`A` + `CNAME`):**
  - Root apex `abzbit.uk` uses an **`A` record** pointing to the EC2 Public IPv4 (`13.60.205.25`).
  - Subdomain `nginx.abzbit.uk` uses a **`CNAME` record** pointing to `abzbit.uk` (never directly to an IP). Whenever an ephemeral EC2 IP rotates across Stop/Start cycles, updating the single root `A` record updates every aliased subdomain automatically.
- **Least-Privilege Security Group:** Inbound HTTP (`80/tcp`) is open publicly (`0.0.0.0/0`), while SSH (`22/tcp`) is restricted strictly to a `/32` workstation IP rather than exposed to internet brute-force scanners.

---

## Implementation Runbook

### 1. Verify Domain Delegation (`NS` Records)
After registering `abzbit.uk`, verify authoritative nameserver delegation from the `.uk` registry:

```bash
$ nslookup -type=NS abzbit.uk
Server:         127.0.0.53
Address:        127.0.0.53#53

Non-authoritative answer:
abzbit.uk       nameserver = eva.ns.cloudflare.com.
abzbit.uk       nameserver = rajeev.ns.cloudflare.com.
```

### 2. Provision EC2 Security Group & Install NGINX on Ubuntu
Configure inbound AWS Security Group rules (`80/tcp` from `0.0.0.0/0`, `22/tcp` from `My IP`), SSH into Ubuntu, and install NGINX:

```bash
sudo apt update && sudo apt install -y nginx
sudo systemctl enable --now nginx

# Verify systemd state, Layer 4 socket binding (0.0.0.0:80), and Layer 7 loopback response
sudo systemctl is-active nginx && sudo systemctl is-enabled nginx
sudo ss -tulpn | grep nginx
curl -I http://127.0.0.1
```

![AWS EC2 Instance & Security Group Rules](./images/01-aws-ec2-security-group.png)
*(Sensitive AWS Account ID, Instance ID, Security Group Rule IDs, and personal `/32` SSH source IP redacted.)*

### 3. Configure Cloudflare DNS (`A` + `CNAME`)
Start in **`DNS only` (Grey Cloud)** mode first to validate direct origin connectivity on TCP port `80` without edge HTTPS proxy mismatches:

| Type | Name | Content / Target | Proxy Status | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **`A`** | `abzbit.uk` (`@`) | `13.60.205.25` | `DNS only` | Maps root domain to EC2 Public IPv4 |
| **`CNAME`** | `nginx` | `abzbit.uk` | `DNS only` | Aliases `nginx.abzbit.uk` to root domain |

![Cloudflare DNS Records](./images/02-cloudflare-dns-records.png)

### 4. End-to-End CLI & Browser Verification
Verify DNS resolution and inspect the full TCP handshake + HTTP headers from an external client:

```powershell
PS> nslookup abzbit.uk
Non-authoritative answer:
Name:    abzbit.uk
Address: 13.60.205.25

PS> curl.exe -Iv http://abzbit.uk
* Host abzbit.uk:80 was resolved.
* IPv4: 13.60.205.25
*   Trying 13.60.205.25:80...
* Established connection to abzbit.uk (13.60.205.25 port 80)
> HEAD / HTTP/1.1
> Host: abzbit.uk
< HTTP/1.1 200 OK
< Server: nginx/1.28.3 (Ubuntu)
```

Confirm live HTTP rendering in the browser:

![Live NGINX Response Over Custom Domain](./images/03-browser-nginx-live.png)

---

## Challenges Encountered & How They Were Solved
1. **PowerShell 5.1 `curl` Alias Trap:** Running `curl -I` in Windows PowerShell 5.1 invoked `Invoke-WebRequest` instead of cURL and prompted for `Uri:`. Invoking **`curl.exe -Iv`** called the native Windows cURL binary directly.
2. **Subdomain `NXDOMAIN` Before Adding `CNAME`:** Creating an `A` record on `@` (`abzbit.uk`) alone caused `curl.exe -Iv http://nginx.abzbit.uk` to fail with `curl: (6) Could not resolve host`. Adding a `CNAME` (`nginx → abzbit.uk`) resolved subdomain traffic cleanly without duplicating hardcoded IPv4 addresses.
3. **Public Screenshot Sanitization:** AWS Console URLs embed the 12-digit AWS Account ID in the browser subdomain (`<account-id>-....console.aws.amazon.com`). Cropped browser chrome and masked resource IDs/personal SSH `/32` IPs before committing to Git.
