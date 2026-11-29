# 01 - Commands, Shells & Binaries

## Key Concepts

- **Commands:** Instructions typed into the terminal to ask the operating system to perform a task. Most commands follow the structure `command [options] [arguments]`.
- **Manual Pages (`man`):** Built-in offline documentation for Linux commands explaining syntax, flags, and exit codes. Use `/keyword` to search inside a man page and `q` to quit.
- **Programs & Binaries:** A **program** is executable software; a **binary** is the compiled machine-code file stored on disk (typically inside `/bin`, `/usr/bin`, or `/usr/local/bin`) that runs when you invoke a command.
- **What is a Shell?** A command-line interpreter that sits between you and the Linux kernel—reading your commands, finding the matching binary in `$PATH`, executing it, and displaying output.
- **Common Shells:**
  - `sh` (Bourne Shell / POSIX default)
  - `bash` (Bourne Again Shell — default on most Linux servers)
  - `zsh` (Z Shell — popular interactive shell with better autocompletion, themes, and plugins)
- **Installing & Setting Zsh as Default:** Install via your package manager (`sudo apt install zsh`), change your login shell with `chsh -s $(which zsh)`, and log out/back in for the change to take effect.
- **Debugging Shell Change Issues:**
  - Verify `zsh` is listed in `/etc/shells` (`cat /etc/shells`).
  - Confirm `which zsh` matches the path passed to `chsh -s`.
  - Remember `echo $SHELL` updates only after starting a new login session (or rebooting/re-logging in).

## Commands

- `man <command>` - Open the manual page for a command
- `which <command>` - Show the full path to the executable binary being invoked
- `type <command>` - Show whether a command is a shell builtin, alias, function, or binary
- `echo "<text>"` - Print text or variable values to stdout
- `grep "<pattern>" <file>` - Search for lines matching a pattern inside a file
- `cat <file>` - Display file contents
- `echo "$SHELL"` - Print the current user's default login shell
- `chsh -s "$(which zsh)"` - Change the default login shell to Zsh
- `cat /etc/shells` - List valid login shells registered on the system

## Examples

```bash
# Inspect where commands live and what kind of command they are
which ls
type cd
type grep

# Read documentation for a command
man grep

# Create a quick file and search inside it
echo "DevOps with Linux" > intro.txt
cat intro.txt
grep "Linux" intro.txt

# Install Zsh and set it as default shell (Debian/Ubuntu)
sudo apt update && sudo apt install -y zsh
which zsh
chsh -s "$(which zsh)"
```

## What I Learned

Every CLI command is either a shell builtin, alias, function, or binary located in `$PATH`. Understanding how the shell resolves commands, reading `man` pages first when stuck, and knowing how to configure and troubleshoot default shells like Zsh lays the groundwork for comfortable daily terminal work.
