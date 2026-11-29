# 05 - Archives, Compression, SSH & Network Security

## Key Concepts

### Hexdumps, Magic Bytes & Archives
- **Hexdumps (`xxd`):** Converts raw binary data into readable ASCII showing line offsets and hexadecimal bytes; `xxd -r` reverts a hexdump back to binary.
- **File Identification (`file`):** Linux determines file types by inspecting **magic bytes (file signatures)** rather than filename extensions:
  - `gzip`: starts with `1f 8b`
  - `bzip2`: starts with `42 5a` (`BZ` in ASCII)
- **Decompression Workflow:** Tools like `gzip -d` and `bzip2 -d` expect `.gz` / `.bz2` extensions, so rename with `mv` as needed after inspecting with `file`, and extract POSIX archives with `tar -xf`.

### IP Address vs. Localhost vs. Port
- **IP Address:** Unique numerical identifier assigned to a network interface so a machine can be reached on a network.
- **Localhost:** Hostname referring to the local machine itself (`127.0.0.1` via `/etc/hosts`). Traffic never leaves the machine.
- **Port:** Number identifying a specific service/process listening on an IP (e.g., `22`/`2220` for SSH, `80`/`443` for HTTP/HTTPS).
- **Analogy:** The **IP address** is a building's street address, and the **port** is the specific apartment number where your friend (the service) lives.

### How SSH Works
- **SSH (Secure Shell)** establishes an encrypted channel enforcing **Confidentiality**, **Integrity**, and **Authentication**:
  1. Connects to the remote **SSH daemon (`sshd`)** and verifies the server's host fingerprint (stored in `~/.ssh/known_hosts`).
  2. Negotiates a temporary **symmetric encryption key** for the session tunnel.
  3. Authenticates the user via password or **key-based auth**.
- **Key-Based Auth:**
  - **Public key:** Stored on the remote server in `~/.ssh/authorized_keys` (the lock).
  - **Private key:** Kept exclusively on your machine (`chmod 400`, never shared). The server sends a cryptographic challenge encrypted with your public key that only your private key can solve—proving identity without the private key ever leaving your machine.

### Raw TCP vs. SSL/TLS vs. SSH
| Tool / Protocol | Transport | Security (CIA Triad) | Use Case |
|---|---|---|---|
| `nc` (Netcat) | Plaintext TCP | None | Raw socket testing / unencrypted services |
| `openssl s_client` (SSL/TLS) | TCP wrapped in TLS | Confidentiality + Integrity (+ Auth if CA-signed) | Securing arbitrary network traffic (HTTPS, APIs, TLS services) |
| `ssh` | Encrypted SSH | Confidentiality + Integrity + Authentication | Remote shell, remote commands, file transfer |

### TLS Handshake & Self-Signed Certificates
- During a **TLS Handshake**, the server presents its **Digital Certificate**, and both sides negotiate protocol (`TLSv1.3`) and session cipher (`AES_256_GCM`).
- **Why Self-Signed Certificates Break Authentication:** Confidentiality and Integrity still work 100%, but **Authentication fails** because no trusted third-party **Certificate Authority (CA)** vouches for the server's identity (leaving room for Man-in-the-Middle impersonation).

## Commands

- `file <file>` - Identify true file format via magic bytes
- `xxd <file>` / `xxd -r <hex> <out>` - Create / reverse a hexadecimal dump
- `gzip -d <file.gz>` / `bzip2 -d <file.bz2>` / `tar -xf <file.tar>` - Decompress or extract archives
- `ssh -i <key> <user>@<host> -p <port>` - Connect over SSH using a private key
- `ssh -p <port> <user>@<host> "<cmd>"` - Run a single remote command non-interactively
- `nc <host> <port>` - Open a raw plaintext TCP connection
- `openssl s_client -quiet -connect <host>:<port>` - Open an SSL/TLS connection (suppressing interactive control bindings)
- `nmap -sV -p <start>-<end> <host>` - Scan a port range and probe running service/SSL versions

## Examples

```bash
# Peel back hexdump + layered compression inside a temp workspace
work_dir=$(mktemp -d)
cp ~/data.txt "$work_dir/" && cd "$work_dir"
xxd -r data.txt data.bin && file data.bin
mv data.bin data.gz && gzip -d data.gz
mv data data.bz2 && bzip2 -d data.bz2
tar -xf data

# Scan ports for SSL services, connect over TLS, and log in with SSH key
nmap -sV -p 31000-32000 localhost
openssl s_client -quiet -connect localhost:31790
chmod 400 sshkey.private
ssh -i sshkey.private bandit17@bandit.labs.overthewire.org -p 2220
```

## What I Learned

Applying `file`, `xxd`, `gzip`/`bzip2`/`tar`, `nc`, `openssl s_client`, `nmap -sV`, and `ssh` in real lab challenges turned abstract concepts like magic bytes, the CIA Triad, TLS handshakes, and public-key authentication into practical troubleshooting instincts.
