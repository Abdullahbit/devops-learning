# Lab: OverTheWire Bandit (Levels 0–20)

## Objective

Complete Levels 0 through 20 of [OverTheWire Bandit](https://overthewire.org/wargames/bandit/) to build hands-on Linux fluency across file handling, `find`, text pipelines, encoding/compression, SSH authentication, raw TCP vs. SSL/TLS networking, port scanning, `diff`, and SUID execution.

> **Note:** Per OverTheWire guidelines, actual level passwords are omitted; only methodology, commands, and takeaways are documented.

## Commands Used & Walkthrough

### Level 0 → 1: Reading a File in Home Directory
Connect via SSH (`ssh bandit0@bandit.labs.overthewire.org -p 2220`) and read `readme`:
```bash
ls
cat readme
```

### Level 1 → 2: Reading a Dashed Filename (`-`)
Prefix `-` with `./` so `cat` treats it as a file path instead of standard input:
```bash
cat ./-
```

### Level 2 → 3: Handling Spaces & Dashes in Filenames
Quote filenames containing spaces (and use `./` or `--` if the filename starts with `-`):
```bash
cat ./"--spaces in this filename--"
```

### Level 3 → 4: Finding Hidden Files
Use `ls -la` inside `inhere` to reveal dotfiles starting with `.`:
```bash
cd inhere
ls -la
cat ./...Hiding-From-You
```

### Level 4 → 5: Identifying Human-Readable Files
Inspect all files in `inhere` with `file` to find the single ASCII text file among binary files:
```bash
cd inhere
file ./*
cat ./-file07
```

### Level 5 → 6: Finding a File by Size & Properties
Search `inhere` for a regular, non-executable file of exact size `1033` bytes:
```bash
find inhere -type f -size 1033c ! -executable
```

### Level 6 → 7: Searching the Filesystem by Owner, Group & Size
Search from `/` for a `33`-byte file owned by `bandit7` and group `bandit6`, discarding permission-denied errors (`2>/dev/null`):
```bash
find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null
```

### Level 7 → 8: Searching Text with `grep`
Locate the password stored next to the word `millionth`:
```bash
grep "millionth" data.txt
```

### Level 8 → 9: Finding a Unique Line
Sort `data.txt` so identical lines become adjacent, then filter for the single line that occurs only once:
```bash
sort data.txt | uniq -u
```

### Level 9 → 10: Extracting Readable Strings from Binary Data
Pull human-readable strings out of `data.txt` and filter for lines preceded by `===`:
```bash
strings data.txt | grep "==="
```

### Level 10 → 11: Decoding Base64 Data
Decode the Base64-encoded contents of `data.txt`:
```bash
base64 -d data.txt
```

### Level 11 → 12: ROT13 Character Rotation
Rotate uppercase and lowercase letters by 13 positions using `tr` without reversing ranges:
```bash
cat data.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m'
```
- `A` maps to `N`, wrapping `N-Z` followed by `A-M` (and `n-za-m` for lowercase).

### Level 12 → 13: Hexdump & Nested Compression
Because the home directory is read-only, create a temporary directory in `/tmp`, reverse the `xxd` hexdump, and repeatedly inspect with `file` and extract:
```bash
tmp_dir=$(mktemp -d)
cp ~/data.txt "$tmp_dir/" && cd "$tmp_dir"

xxd -r data.txt data.bin
file data.bin

# Repeat based on `file` output:
# gzip (magic bytes: 1f 8b)  -> mv <file> <file>.gz  && gzip -d <file>.gz
# bzip2 (magic bytes: 42 5a) -> mv <file> <file>.bz2 && bzip2 -d <file>.bz2
# POSIX tar archive          -> tar -xf <file>
```

### Level 13 → 14: SSH Key-Based Authentication
Authenticate to `bandit14` using the provided private key instead of a password:
```bash
ssh -i sshkey.private bandit14@localhost -p 2220
cat /etc/bandit_pass/bandit14
```

### Level 14 → 15: Submitting Data Over Raw TCP
Connect to port `30000` on `localhost` using Netcat and submit the current level password over plaintext TCP:
```bash
nc localhost 30000
```

### Level 15 → 16: Connecting Over SSL/TLS
Port `30001` rejects raw plaintext connections from `nc` and requires a TLS handshake. Use `openssl s_client`:
```bash
openssl s_client -connect localhost:30001
```

### Level 16 → 17: Port Scanning, Service Detection & SSH Key Setup
1. Scan ports `31000–32000` on `localhost` with service detection (`-sV`) to distinguish echo servers from the real SSL/TLS service:
   ```bash
   nmap -sV -p 31000-32000 localhost
   ```
   ```text
   PORT      STATE SERVICE VERSION
   31046/tcp open  echo
   31518/tcp open  ssl/echo
   31691/tcp open  echo
   31790/tcp open  ssl/unknown
   31960/tcp open  echo
   ```
2. Connect to port `31790` using `-quiet` (avoids interactive `s_client` triggers like `R`/`Q` when sending credentials):
   ```bash
   openssl s_client -quiet -connect localhost:31790
   ```
3. Save the returned SSH private key in `/tmp`, lock down permissions, and log into `bandit17`:
   ```bash
   tmp_dir=$(mktemp -d)
   nano "$tmp_dir/sshkey.private"
   chmod 400 "$tmp_dir/sshkey.private"
   ssh -i "$tmp_dir/sshkey.private" bandit17@bandit.labs.overthewire.org -p 2220
   ```

### Level 17 → 18: Comparing Files with `diff`
Find the single line that changed between `passwords.old` and `passwords.new`:
```bash
diff passwords.old passwords.new
```

### Level 18 → 19: Bypassing `.bashrc` Auto-Logout
Since the remote `.bashrc` closes interactive sessions immediately upon SSH login, pass a non-interactive command directly to `ssh`:
```bash
ssh -p 2220 bandit18@bandit.labs.overthewire.org "cat readme"
```

### Level 19 → 20: Using a Setuid (SUID) Binary
Run `./bandit20-do` with no arguments to check usage, then use it to read the next level's password file as `bandit20`:
```bash
./bandit20-do
./bandit20-do whoami
./bandit20-do cat /etc/bandit_pass/bandit20
```

## Challenges

- **Special filenames (Levels 1–3):** Filenames starting with `-` or containing spaces break naive `cat` invocations; using `./` and double quotes solves both cleanly.
- **Read-only home directory (Level 12):** Couldn't write extracted files in `~`; solved by working inside a unique `/tmp` directory created with `mktemp -d`.
- **Plain `nmap` vs. `nmap -sV` (Level 16):** Basic `nmap -p 31000-32000 localhost` reported all open ports as `unknown`. Adding `-sV` revealed which ports were `echo` vs. `ssl/unknown`.
- **Overly permissive SSH private key (Level 16 → 17):** OpenSSH refused the saved key with a "too wide permissions" error; fixed with `chmod 400 sshkey.private`.
- **`openssl s_client` interactive control characters:** Used `-quiet` so input wasn't interrupted by `s_client` control commands.

## What I Learned

- Combining Unix filters (`find`, `grep`, `sort | uniq -u`, `strings`, `base64`, `tr`, `diff`) solves complex text extraction without writing custom code.
- `file` and magic bytes are the reliable way to identify compressed/archived payloads regardless of filename.
- Raw TCP (`nc`), TLS (`openssl s_client`), and SSH serve distinct layers of network communication and security.
- SSH supports non-interactive single-command execution, and SUID binaries execute commands under the binary owner's effective UID.
