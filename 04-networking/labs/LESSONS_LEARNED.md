# Networking Module — Mistakes & Lessons Learned

A raw engineering log of troubleshooting moments, mental-model corrections, and cloud networking gotchas from deploying `abzbit.uk` + Cloudflare DNS + NGINX on AWS EC2.

---

## 1. `Connection Timed Out` vs. `Connection Refused` (Reversed Mental Model Fixed)
- **Initial Assumption:** Assumed an instant `Connection refused` meant the AWS Security Group blocked the request, and a slow timeout meant NGINX was down.
- **Actual Packet Behavior:** It is the **exact opposite**:
  - **`Connection timed out` (~30s hang) = Firewall / AWS Security Group block (or stale IP/route).** AWS Security Groups silently **DROP** unauthorized TCP `SYN` packets without sending anything back, forcing the client to retry until timing out.
  - **`Connection refused` (instant, milliseconds) = Security Group ALLOWED traffic, and NGINX is stopped/unbound.** To *refuse* a connection, the packet must reach the Ubuntu kernel—when no process is bound to port `80` (or it only binds to `127.0.0.1`), the Linux kernel immediately replies with a **TCP `RST` (Reset)** packet.

## 2. Windows PowerShell 5.1 `curl` Alias (`Invoke-WebRequest`)
- **Problem:** Running `curl -I http://13.60.205.25` in Windows PowerShell 5.1 halted with `cmdlet Invoke-WebRequest... Supply values for the following parameters: Uri:`.
- **Fix & Lesson:** In PowerShell 5.1, `curl` is a built-in alias for `Invoke-WebRequest`. Always invoke **`curl.exe -Iv <url>`** on Windows to execute the real `C:\Windows\System32\curl.exe` binary with standard POSIX flags.

## 3. Root Apex (`@`) `A` Record Does Not Cover Subdomains (`NXDOMAIN`)
- **Problem:** After creating the root `A` record (`abzbit.uk → 13.60.205.25`), querying `nginx.abzbit.uk` failed with `Non-existent domain` / `curl: (6) Could not resolve host`.
- **Fix & Lesson:** DNS never resolves undeclared subdomains automatically (unless a wildcard `*` exists). Furthermore, instead of creating a second `A` record with a duplicate IP address, create a **`CNAME` record** (`nginx → abzbit.uk`). `CNAME` is a DNS phonebook alias (never points to an IP, and is not an HTTP proxy)—updating the single root `A` record automatically updates every `CNAME` subdomain when an ephemeral EC2 IP changes.

## 4. Ephemeral EC2 Public IPv4 Across Stop/Start Cycles
- **Gotcha:** **Rebooting** an EC2 instance preserves its Public IPv4, whereas **Stopping and Starting** releases the default Public IPv4 back to AWS and assigns a new one—silently breaking hardcoded DNS `A` records.
- **Fix & Lesson:** Re-verify the instance's Public IPv4 after every Stop/Start cycle and update the root `A` record (or attach an **Elastic IP**, remembering to release unattached Elastic IPs when finished so AWS doesn't bill idle IPv4 charges).

## 5. CIDR Subnetting Math & Technical Precision Fixes
- **`/24` vs. `/16`:** Every IPv4 octet is strictly **8 bits** (pad leading zeros: `1` = `00000001`). `192.168.x.x` is `/16`, while `/24` locks the first **three** octets (`192.168.1.x`).
- **3-Step Subnet Formula:** $\text{Host Bits} = 32 - \text{Prefix}$ → $\text{Total IPs} = 2^{\text{Host Bits}}$ → subtract `2` for standard usable hosts, or subtract **`5` inside AWS VPC subnets** (AWS reserves `.0`, `.1` router, `.2` DNS, `.3` future, and broadcast).
- **Cloudflare Proxy Modes & TLD Traps:** Start lab tests in Cloudflare **`DNS only` (Grey Cloud)** when testing plain HTTP port `80` (Orange Cloud proxies traffic through Cloudflare's Anycast Edge IPs for DDoS/WAF/TLS protection, which can throw Error `521` if origin HTTPS isn't configured properly), and avoid `.dev`/`.app` TLDs for plain HTTP labs because browsers enforce HSTS `https://` preloading on them.

## 6. Redacting Cloud Console Screenshots Before `git push`
- **Security Catch:** AWS Console URLs expose your **12-digit AWS Account ID** right in the browser address bar (`<12-digit-id>-....console.aws.amazon.com`), alongside internal `i-...` / `sgr-...` IDs and your personal `/32` home IP on SSH port `22`. Always crop browser chrome and redact account/IP identifiers before pushing screenshots to a public repository.
