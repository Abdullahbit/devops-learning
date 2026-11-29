# 01 - Linux Fundamentals

Linux is the foundation of DevOps—most servers, containers, and cloud infrastructure run on Linux. This folder documents my notes and hands-on lab solutions from the CoderCo Linux module, OverTheWire Bandit (Levels 0–20), and SadServers troubleshooting scenarios.

## Completed Notes

- [01 - Commands, Shells & Binaries](./notes/01-commands-shells-and-binaries.md)
- [02 - Linux File System, File Management & Vim](./notes/02-filesystem-and-vim.md)
- [03 - Users, Groups & File Permissions](./notes/03-users-groups-and-permissions.md)
- [04 - Standard Streams, Environment Variables, Aliases & CLI Shortcuts](./notes/04-streams-env-aliases-and-shortcuts.md)
- [05 - Archives, Compression, SSH & Network Security](./notes/05-archives-ssh-and-networking.md)

## Completed Labs

- [Lab 01: OverTheWire Bandit (Levels 0–20)](./labs/lab01-overthewire-bandit.md)
- [Lab 02: SadServers — "Saskatoon": Counting IPs](./labs/lab02-sadservers-saskatoon.md)
- [Lab 03: SadServers — "Saint John": What Is Writing to This Log File?](./labs/lab03-sadservers-saint-john.md)

## Folder Structure

```
01-linux/
├── notes/       # Structured study guides covering lessons 13–57
├── labs/        # OverTheWire Bandit (0–20) & SadServers walkthroughs
└── projects/    # Hands-on Linux projects
```

## Key Skills Practiced

- Navigating the Linux filesystem, Vim basics, and handling special filenames
- Managing users, groups, ownership (`chown`), and permissions (symbolic, binary, octal)
- Redirecting standard streams (`stdin`/`stdout`/`stderr`), environment variables, aliases, and CLI shortcuts
- Text processing pipelines (`awk`, `sort`, `uniq`, `grep`, `strings`, `tr`, `diff`)
- Inspecting archives & hexdumps (`file`, `xxd`, `gzip`, `bzip2`, `tar`)
- Remote access & security (`ssh`, `nc`, `openssl s_client`, `nmap -sV`, `lsof`)
