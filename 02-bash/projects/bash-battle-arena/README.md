# Bash Battle Arena (Levels 1–15)

A 15-level hands-on Bash scripting challenge built and tested on an **AWS EC2 (Ubuntu)** Linux instance, progressing from basic file creation and conditionals to real-time directory monitoring (`inotifywait`), config file parsing, backup rotation, and interactive sysadmin menus.

> **Debugging Journal:** See [LESSONS_LEARNED.md](./LESSONS_LEARNED.md) for a raw log of every bug, syntax error, and takeaway from Levels 1–15.

## Levels & Scripts

| Level | Topic | Script |
|---|---|---|
| Level 1 | The Basics (`mkdir -p`, `touch`, `ls`) | [level01.sh](./level01.sh) |
| Level 2 | Variables & Loops | *(pending push from EC2)* |
| Level 3 | Conditional Statements (`-f`) | *(pending push from EC2)* |
| Level 4 | File Manipulation (`cp`, wildcards, idempotency) | [level04.sh](./level04.sh) |
| **Level 5** | **Boss Battle 1 — Combining Basics** | [level05-boss-battle.sh](./level05-boss-battle.sh) |
| Level 6 | Argument Parsing (`wc -l`, `${1:-}`) | [level06.sh](./level06.sh) |
| Level 7 | File Sorting by Size (`ls -lSr`) | [level07.sh](./level07.sh) |
| Level 8 | Multi-File Log Searcher (`grep -l`) | [level08.sh](./level08.sh) |
| Level 9 | Real-Time Directory Monitor (`inotifywait`) | [level09.sh](./level09.sh) |
| **Level 10** | **Boss Battle 2 — Intermediate Scripting** | [level10-boss-battle.sh](./level10-boss-battle.sh) |
| Level 11 | Automated Disk Space Report (`du -sk`, `awk`) | [level11.sh](./level11.sh) |
| Level 12 | Configuration File Parser (`IFS='='`) | [level12.sh](./level12.sh) |
| Level 13 | Backup Script with Rotation (`ls -1t`, `tail`, `xargs`) | [level13.sh](./level13.sh) |
| Level 14 | Interactive System Menu (`while true`, `case`) | [level14.sh](./level14.sh) |
| **Level 15** | **Boss Battle 3 — Advanced Sysadmin Menu** | [level15-boss-battle.sh](./level15-boss-battle.sh) |

## Prerequisites & How to Run

```bash
# Required for Level 9 on Ubuntu/Debian:
sudo apt update && sudo apt install -y inotify-tools

# Make any level executable and run it:
chmod +x level01.sh
./level01.sh
```
