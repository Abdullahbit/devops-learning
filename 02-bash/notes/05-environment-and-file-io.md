# 05 - Environment Variables, File I/O & Checksums

## Key Concepts

### Permanent `PATH` Changes & Environment Variables
- **Environment Variables:** Key-value containers that expose system, user, and runtime configuration to shells and scripts. Reference them with `$VAR_NAME`.
- **Standard Environment Variables:**
  - `$HOME` - Current user's home directory
  - `$LOGNAME` - Login username
  - `$SHELL` - Path to the default login shell
  - `$PWD` - Current working directory
  - `$PATH` - Colon-separated directories searched for executables
  - `$LANG` - Default system locale/language
- **Making `PATH` Changes Permanent:** Exporting a new directory to `PATH` in the terminal only lasts for the current session. To persist it across sessions, append the `export` line to your shell profile (`~/.zshrc` for Zsh or `~/.bashrc` for Bash) and reload it with `source`.

### Reading Files Safely (`while IFS= read -r`)
- **Loop Trigger (Exit Code):** `while` runs as long as `read` returns exit code `0` (a line was read). At End of File (`EOF`), `read` returns `1` and the loop stops immediately.
- **Line Protection:**
  - `IFS=` (temporary empty assignment before `read`) preserves leading and trailing whitespace.
  - `-r` prevents `read` from interpreting backslashes (`\`) as escape characters.
  - `line` is the variable holding the current line.
- **Line-by-Line Flow (`done < "$file_path"`):** Input redirection opens the file once as continuous `stdin` for the loop, advancing an internal file pointer line by line until `EOF`.
- **Input Redirection vs. `cat | while` (Subshell Pitfall):**
  - Both allow processing logic (like `if` checks or counters such as `error_count++`), **but** `cat "$file" | while ...` runs the loop inside a **subshell**—meaning any variable updates made inside the loop are lost once it finishes!
  - **Best Practice:** Always prefer input redirection (`done < "$file_path"`) so the loop runs in the current shell and preserves variable changes.

### Writing Files (`>` vs. `>>`)
- Single **`>` (Overwrite):** Creates the file if missing; wipes and replaces all existing content if it already exists.
- Double **`>>` (Append):** Creates the file if missing; preserves existing content and adds new output to the end.
- **DevOps Rule:** Use `>>` for logs and audit reports to preserve history; use `>` only when you intentionally want a clean/fresh file.

### File Checksums & Integrity Verification
- **Purpose:** A checksum (cryptographic hash) acts as a unique fingerprint to verify **file integrity**. Due to the **Avalanche Effect**, changing even a single space completely alters the hash.
- **Algorithms:**
  - `sha256sum` - Secure industry standard (recommended).
  - `md5sum` - Older and cryptographically weaker (only suitable for basic accidental-corruption checks).
  - Both come pre-installed on Linux (on macOS, use `shasum -a 256` / `md5` or install GNU coreutils via Homebrew).
- **DevOps Rule (Fail Fast):** If checksums do not match in a CI/CD pipeline, immediately abort with a non-zero exit code (`exit 1`) to block corrupted or tampered artifacts from reaching production.

## Commands

- `echo 'export PATH="$PATH:$HOME/my_scripts"' >> ~/.zshrc` - Permanently add a script directory to `PATH` (use `~/.bashrc` for Bash)
- `source ~/.zshrc` - Reload shell configuration without restarting the terminal
- `while IFS= read -r line; do ... done < "$file"` - Read a file line by line safely in the current shell
- `>` / `>>` - Redirect stdout to overwrite (`>`) or append (`>>`) a file
- `sha256sum <file>` / `md5sum <file>` - Generate SHA-256 or MD5 cryptographic checksums

## Examples

### Updating `PATH` & Reading Standard Environment Variables
```bash
#!/bin/bash

# Make a custom scripts directory available system-wide (Zsh)
# echo 'export PATH="$PATH:$HOME/my_scripts"' >> ~/.zshrc
# source ~/.zshrc

echo "Home directory:    $HOME"
echo "Login username:    $LOGNAME"
echo "Default shell:     $SHELL"
echo "Current directory: $PWD"
echo "Executable paths:  $PATH"
echo "Default language:  $LANG"
```

### Reading Files Line by Line (Best Practice)
```bash
#!/bin/bash

read_file() {
    local file_path="$1"
    while IFS= read -r line; do
        echo "$line"
    done < "$file_path"
}
```

### Writing & Appending to Files
```bash
#!/bin/bash

# Overwrite file content
write_to_file() {
    local file_path="$1"
    local data="$2"
    echo "$data" > "$file_path"
}

# Append a new line to file
append_to_file() {
    local file_path="$1"
    local data="$2"
    echo "$data" >> "$file_path"
}
```

### Calculating & Verifying File Checksums
```bash
#!/bin/bash

calculate_md5sum() {
    local file_path="$1"
    md5sum "$file_path"
}

calculate_sha256sum() {
    local file_path="$1"
    sha256sum "$file_path"
}

compare_checksum() {
    local checksum1="$1"
    local checksum2="$2"

    if [[ "$checksum1" == "$checksum2" ]]; then
        echo "Checksums match. File is intact."
        return 0
    else
        echo "Checksums do not match! File integrity is compromised."
        return 1
    fi
}
```

## Real-World Sysadmin & File I/O Patterns (From Bash Battle Arena)

- **Parsing `KEY=VALUE` config files (skipping blanks & `#` comments):**
  ```bash
  while IFS='=' read -r key value; do
      [[ -z "$key" || "$key" == \#* ]] && continue
      echo "Key: $key | Value: $value"
  done < "$config_file"
  ```
- **Sorting files by size (smallest → largest):** `ls -lSr "$dir"/*.txt` (`-S` sorts largest-first, `-r` reverses).
- **Searching logs for matching filenames vs. silent checks:** `grep -l` prints only matching filenames; `grep -q` stays silent and sets only the exit code (ideal inside `if grep -q ...; then`).
- **Directory disk usage threshold check:** `du -sk "$dir" | awk '{print $1}'` returns a clean integer (in KB) ready for `[[ "$usage" -gt "$threshold" ]]`. *(Remember `$(...)` for command substitution — never `var= du ...`!)*
- **Real-time directory monitoring on Linux (`inotifywait`):**
  ```bash
  inotifywait -m -r -e create,modify,delete --format '%w%f' "$watch_dir" | while read -r event; do
      if [[ -e "$event" ]]; then
          echo "$(date +'%Y-%m-%d %H:%M:%S') - Created/Modified: $event" >> changes.log
      else
          echo "$(date +'%Y-%m-%d %H:%M:%S') - Deleted: $event" >> changes.log
      fi
  done
  ```
- **Backup rotation (keep newest `N` backups, delete older ones):**
  ```bash
  # Keep the 5 most recent backups and remove anything from line 6 onward
  ls -1t "$backup_dir" | tail -n +6 | xargs -I {} rm -rf "$backup_dir/{}"
  ```

## What I Learned

Mastering environment variables (`PATH`, `~/.zshrc`/`~/.bashrc`), safe file reading (`while IFS= read -r ... done < "$file"` instead of `cat | while` subshells), `>` vs. `>>` redirection, and `sha256sum` integrity checks gives you the essential building blocks for reliable DevOps scripts and fail-fast CI/CD pipelines.
