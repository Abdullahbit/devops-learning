# 04 - Standard Streams, Environment Variables, Aliases & CLI Shortcuts

## Key Concepts

- **Standard Streams:** Every Linux process automatically connects to three I/O channels (file descriptors):
  - **`stdin` (`0`):** Standard input (keyboard or piped/redirected input)
  - **`stdout` (`1`):** Standard output (normal command results)
  - **`stderr` (`2`):** Standard error (error/warning messages, kept separate from `stdout`)
- **Redirection & Pipes:**
  - `>` / `>>` — Redirect `stdout` to overwrite / append a file
  - `2>` / `2>/dev/null` — Redirect `stderr` to a file or discard errors silently (very handy with `find /`)
  - `&>` — Redirect both `stdout` and `stderr` to the same file
  - `|` — Pipe `stdout` of one command into `stdin` of the next
- **Environment Variables:** Key-value pairs storing session and system configuration (`$PATH`, `$HOME`, `$USER`, `$SHELL`). Setting a variable in the terminal only lasts for the current session; add `export VAR="value"` to `~/.zshrc` (or `~/.bashrc`) to make it permanent.
- **Aliases:** Custom command shortcuts that save typing repetitive flags (e.g., `ll='ls -la'`). Like environment variables, terminal aliases are temporary until added to `~/.zshrc` and reloaded with `source`.
- **Linux CLI Productivity Shortcuts:** Using `history`, `!N`, and `Ctrl + R` reverse search avoids retyping long commands and pipelines.

## Commands

- `cmd > out.txt` / `cmd >> out.txt` - Overwrite / append `stdout` to a file
- `cmd 2> err.txt` / `cmd 2>/dev/null` - Save or discard `stderr`
- `env` / `printenv` - List all exported environment variables
- `export VAR="value"` - Set and export an environment variable for child processes
- `alias name='command'` / `unalias name` - Create or remove a command alias
- `source ~/.zshrc` - Reload shell configuration in the current session
- `history` - Display command history with line numbers
- `!<number>` - Re-execute command `<number>` from `history` (e.g., `!220`)
- `Ctrl + R` - Reverse interactive search through command history (`Ctrl + R` again cycles matches; `Enter` executes; `Ctrl + J` inserts onto the prompt without executing)
- `Ctrl + A` / `Ctrl + E` - Jump to beginning / end of the current command line
- `Ctrl + C` / `Ctrl + L` - Cancel running command / clear terminal screen

## Examples

```bash
# Separate stdout and stderr (discarding "Permission denied" noise)
find / -name "nginx.conf" 2>/dev/null

# Save both stdout and stderr to a log file
./backup.sh > backup.log 2>&1

# Temporary vs. persistent environment variables
export APP_ENV="staging"
echo "$APP_ENV"

# Create useful aliases in ~/.zshrc
alias ll='ls -la'
alias gs='git status'
source ~/.zshrc

# Replay command #220 from history
history | grep ssh
!220
```

## What I Learned

Separating `stdout` (`1`) from `stderr` (`2`) lets you build clean pipelines without error messages polluting command output. Pairing persistent environment variables and aliases in `~/.zshrc` with `history` and `Ctrl + R` turns the terminal into a fast, customized workspace.
