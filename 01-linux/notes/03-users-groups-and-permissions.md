# 03 - Users, Groups & File Permissions

## Key Concepts

- **The `root` User & `sudo`:** `root` (UID `0`) has unrestricted control over the entire OS. Always operate as a regular user and elevate only specific administrative commands with `sudo` (Principle of Least Privilege).
- **Dangerous Commands (`rm -rf /`):** Running recursive forced deletion as root can wipe an entire system. Always double-check paths and variables before running `sudo rm -rf`.
- **Users & Groups:** Every file and directory in Linux is owned by one **user** and one **group**. In `ls -l` output:
  - **Column 1:** File type (`-` file, `d` directory, `l` symlink) + 9 permission characters (`rwx` for user, group, others)
  - **Column 3:** Owning **user**
  - **Column 4:** Owning **group**
- **Permission Representations (String, Binary, Octal):**
  | Permission | Symbol | Binary | Octal Value |
  |---|---|---|---|
  | Read | `r` | `100` | `4` |
  | Write | `w` | `010` | `2` |
  | Execute | `x` | `001` | `1` |
  | None | `-` | `000` | `0` |
- **Common Octal Permission Presets:**
  - `755` (`rwxr-xr-x`) — Standard for directories and executable scripts
  - `644` (`rw-r--r--`) — Standard for regular readable files
  - `600` (`rw-------`) — Owner read/write only (sensitive config files)
  - `400` (`r--------`) — Owner read-only (**required for SSH private keys**; broader permissions trigger OpenSSH's "too wide permissions" error)
- **Symbolic `chmod` & Grouping:** Combine scopes (`u` user, `g` group, `o` others, `a` all), operators (`+` add, `-` remove, `=` set exact), and permissions (`r`, `w`, `x`) — e.g., `chmod ug+rx,o-rwx script.sh`.
- **Ownership Changes:** `chown` changes the owning user (and optionally group); `chgrp` changes only the group.

## Commands

- `sudo <command>` - Execute a command with superuser privileges
- `whoami` / `id` - Display current username / UID, GID, and group memberships
- `ls -l <file>` - View file permissions (col 1), owner (col 3), and group (col 4)
- `sudo useradd -m <user>` / `sudo passwd <user>` - Create a new user with home directory / set password
- `sudo groupadd <group>` / `sudo usermod -aG <group> <user>` - Create a group / append user to group
- `chmod <mode> <file>` - Change permissions using octal (`755`, `400`) or symbolic (`u+x`, `go-w`) notation
- `sudo chown <user>:<group> <file>` - Change file or directory user and group ownership
- `sudo chgrp <group> <file>` - Change group ownership

## Examples

```bash
# Inspect ownership and permissions
ls -l data.txt

# Symbolic chmod (single and grouped scopes)
chmod +x deploy.sh
chmod u=rwx,g=rx,o= deploy.sh
chmod ug+rw,o-rwx config.env

# Octal chmod
chmod 755 deploy.sh
chmod 644 README.md
chmod 400 sshkey.private

# Change ownership of a directory recursively
sudo chown -R devops:devops /opt/myapp
```

## What I Learned

Reading `ls -l` permission strings and converting effortlessly between `rwx`, binary, and octal (`4/2/1`) is a core DevOps skill—especially when securing SSH keys (`chmod 400`), making scripts executable (`chmod +x`), and fixing service ownership with `chown`.
