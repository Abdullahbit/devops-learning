# 02 - Linux File System, File Management & Vim

## Key Concepts

- **Linux File System Hierarchy:** Everything in Linux starts from a single root directory `/`:
  - `/home` - Personal home directories for standard users
  - `/root` - Home directory for the `root` superuser
  - `/etc` - System-wide configuration files
  - `/var` - Variable data such as logs (`/var/log`) and caches
  - `/tmp` - World-writable temporary directory (ideal when a home directory is read-only)
  - `/bin` & `/usr/bin` - Essential user binaries and installed applications
- **File & Directory Management:** Create files (`touch`, `echo >`), inspect contents (`cat`, `head`, `tail`), copy (`cp`), move/rename (`mv`), delete (`rm`, `rmdir`, `rm -r`), and search (`find`).
- **Dealing with Spaces in Names:** The shell splits arguments on whitespace. Handle filenames containing spaces by either **quoting** (`"my folder"`) or **escaping** with a backslash (`my\ folder`). Best practice in DevOps: avoid spaces and use hyphens (`my-folder`) or underscores (`my_folder`).
- **Vim Text Editor:** Modal terminal editor installed on virtually every Linux server:
  - **Normal mode (`Esc`):** Navigate, copy, paste, and delete text.
  - **Insert mode (`i`, `a`, `o`):** Type text directly.
  - **Command-line mode (`:`):** Save, quit, and search/replace (`:w`, `:q`, `:wq`, `:q!`).

## Commands

### File & Directory Commands
- `pwd` / `cd <dir>` / `ls -la` - Print working directory, change directory, list all files with details
- `touch <file>` - Create an empty file (or update its timestamp)
- `cat <file>` - Print entire file contents
- `head -n <N> <file>` / `tail -n <N> <file>` - Show first or last `N` lines (`tail -f` follows live logs)
- `cp <src> <dst>` / `cp -r <dir1> <dir2>` - Copy files or directories recursively
- `mv <src> <dst>` - Move or rename files/directories
- `rm <file>` / `rm -r <dir>` / `rmdir <empty_dir>` - Remove files, non-empty directories, or empty directories
- `mkdir -p a/b/c` - Create nested directories
- `find <path> -type f -user <u > -group <g> -size <n>c` - Search files by type, ownership, or size
- `mktemp -d` - Create a unique temporary directory in `/tmp`

### Essential Vim Navigation & Editing
- `i` / `Esc` - Enter Insert mode / return to Normal mode
- `h`, `j`, `k`, `l` - Move left, down, up, right
- `w` / `b` - Jump forward / backward by word
- `0` / `$` - Jump to start / end of current line
- `gg` / `G` - Jump to top / bottom of file
- `dd` / `yy` / `p` - Delete (cut) line / yank (copy) line / paste
- `u` / `Ctrl + R` - Undo / redo
- `/<term>` (`n` / `N`) - Search forward (next / previous match)
- `:wq` / `:q!` - Save and quit / quit without saving

## Examples

```bash
# Create nested folders and handle spaces safely
mkdir -p projects/linux-basics
mkdir "my notes"
touch "my notes/day 1.txt"
ls -la my\ notes/

# Inspect log files without dumping thousands of lines
head -n 20 /var/log/syslog
tail -n 20 /var/log/syslog

# Find a 33-byte file owned by a specific user and group
find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null

# Copy, rename, and remove files
cp intro.txt intro-backup.txt
mv intro-backup.txt archive.txt
rm archive.txt
```

## What I Learned

Navigating the Linux filesystem confidently, quoting filenames with spaces, using `head`/`tail`/`find` for inspection, and knowing core Vim modes and shortcuts means I can edit configs and inspect servers directly over SSH without needing a GUI.
