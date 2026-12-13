# Bash Battle Arena — Mistakes & Lessons Learned

A raw log of the dumb bugs, syntax errors, and "aha!" moments I hit while solving Levels 1–15 on an AWS EC2 instance.

---

## Level 1: Accidentally Turning Commands Into Folders
- **What happened:** Ran `./level01.sh`, did `ls -la`, and somehow had directories literally named `,` and `touch`, plus `Arena/` had a link count of `5` (meaning my `.txt` files were actually folders too).
- **Why:** `mkdir -p` and `touch` ended up on the same line, so `mkdir` treated `touch` and the filenames as directory names. Also put `bash-battle-arena/` in the repo root at first instead of `02-bash/projects/`.
- **Fix:** Cleaned up with `rm -rf , touch Arena`, moved the project to `02-bash/projects/bash-battle-arena/`, and kept `mkdir -p` and `touch` on separate lines.

## Level 2: Fighting C-Style `for` Loop Syntax & `echo`
- **What happened:** Wrote `for counter ((counter=0; ...))` and `echo "$counter"\n`.
- **Why:** Mixed up Bash's list-loop syntax (`for x in ...`) with the C-style arithmetic loop (`for ((...))`), started counting from `0` instead of `1`, and forgot `echo` already adds a newline (`\n` outside quotes just prints a literal `n`).
- **Fix:** Dropped the extra `counter` before `((`, started at `1`, removed `\n` and extra `;`s, and added `set -euo pipefail`.

## Level 3: `$1` Unbound Variable, `[[ ]]` Spaces & `-eq` vs `-f`
- **What happened (3 bugs in one level):**
  1. Hit `line 5: $1: unbound variable` because `set -u` caught me referencing `$1` without passing an argument.
  2. Hit `[[Arena/hero.txt: No such file or directory` because I didn't put spaces after `[[` (Bash glued `[[` to the path and looked for a command with that name).
  3. Tried checking `[[ $file_path -eq Arena/hero.txt ]]` and got `syntax error near -eq`.
  4. Also `cd Arena` and ran `./level03.sh`, forgetting `./` means *current directory* (`../level03.sh` from inside `Arena`).
- **Why / Takeaway:**
  - `-eq` is strictly for **integers**, `==` is for **strings in memory**, and neither checks the hard drive.
  - To check if a file actually exists on disk, you need `-f` (`if [[ -f "$file_path" ]]; then`), with spaces inside `[[ ... ]]`.
  - Always test **both** paths (`hero.txt` missing AND `hero.txt` present).

## Level 4: Idempotency Traps, Hardcoding & Strict Mode Placement
- **What happened (3 design/syntax traps):**
  1. Used plain `mkdir Backup` without `-p`, which breaks the script on the second run (`File exists`) because `set -e` immediately kills execution on any non-zero exit code.
  2. Accepted `$1` into `local files_path="$1"` and checked `[[ -d $files_path ]]`, but accidentally hardcoded `cp Arena/*.txt` inside the `if` block instead of using the variable (and forgot quotes around `$files_path` inside `[[ ]]`).
  3. Put `set -euo pipefail` inside the function instead of at the top of the script, and didn't guard against an empty directory (where `*.txt` matches nothing and triggers `set -e`).
- **Why / Takeaway:**
  - Never delete `-e` just to silence errors—make commands **idempotent** instead (use `mkdir -p` so re-running the script safely succeeds).
  - Always quote variables (`"$files_path"`) to handle spaces in paths, and don't hardcode paths after accepting them as arguments (`./level04.sh ./Arena` with `${1:-}` fallback).
  - Put `set -euo pipefail` right under the shebang (`#!/bin/bash`) so it governs the entire script, and handle empty glob matches gracefully (`2>/dev/null || echo ...`).

## Level 5: Boss Battle 1 — Scope, Relative Paths & `&&` Traps
- **What happened (3 bugs before getting it clean):**
  1. Wrote `ls Battlefield && Archive`, thinking `&&` groups arguments for `ls` (Bash actually tried to run `Archive` as a separate command).
  2. Defined `local the_file="knight.txt"` inside the function—missing the `Battlefield/` directory prefix—and then passed `"$the_file"` outside the function where the `local` variable doesn't exist (`unbound variable` under `set -u`).
  3. Almost forgot `-p` on `mkdir Battlefield` and `mkdir Archive`, which would have broken idempotency on re-runs.
- **Why / Takeaway:**
  - `&&` chains **commands**, not arguments (`ls Battlefield Archive` needs just a space).
  - `local` variables strictly live inside their function scope—don't reference them at the bottom of the script when calling the function.
  - Always match the exact relative path (`Battlefield/knight.txt`) where `touch` created the file, and put `ls` *after* `fi` so directory contents print regardless of whether the file was moved on an earlier run.

## Level 6: Argument Parsing, `wc -l`, and Function Scopes
- **What happened (3 bugs before getting it clean):**
  1. Tried checking for an empty argument with `[[ "$file_name" -eq " " ]]`—which fails because `-eq` is only for integers and `" "` is a space character, not an empty string—and accidentally flipped the `if/else` branches.
  2. Passed bare `$1` to `check_lines $1` at the bottom of the script, which crashed with `$1: unbound variable` under `set -u` before ever reaching the `if` check inside the function.
  3. Didn't realize at first that functions have their own isolated `$1` scope, so passing `"${1:-}"` when calling the function is what bridges the CLI argument into the function.
- **Why / Takeaway:**
  - Use `-z` (`[[ -z "$file_name" ]]`) to check for an empty string, and wrap CLI arguments in `"${1:-}"` when passing them to a function so `set -u` doesn't kill the script when no argument is given.
  - `wc -l file` prints `count filename`, while `wc -l < file` feeds the file via `stdin` and outputs the clean number only—super handy when capturing counts into variables.

## Level 7: File Sorting by Size, Path Gluing & `stderr` Redirection
- **What happened (2 main traps):**
  1. Wrote `ls -l *.txt "$file_path"` with a space between the glob and the path—Bash treated them as two separate arguments, looking for `*.txt` in the current directory (failing with `No such file or directory`) and then listing *everything* inside `./Arena` (including non-`.txt` files).
  2. Forgot `-Sr` initially (`ls -l` sorts alphabetically by default, which hid the bug while all files were `0` bytes) and didn't guard against empty directories failing under `set -e`.
- **Why / Takeaway:**
  - Glue the glob directly onto the quoted directory variable (`"$file_path"/*.txt`)—keep `"$file_path"` quoted for spaces, but leave `*.txt` outside quotes so Bash actually expands the wildcard.
  - Combine `-lSr` (`-S` sorts largest-first, `-r` reverses to smallest-first) and append `2>/dev/null || echo ...` (`2>` redirects `stderr` to `/dev/null`, and `||` acts as an "otherwise" fallback that returns exit code `0` so `set -e` doesn't kill the script).

## Level 8: Multi-File Log Searching with `grep -l` & Argument Ordering
- **What happened (2 quick bugs):**
  1. Swapped `$1` and `$2` inside the function compared to how I called it (`search_script "lit" "./test.log"`), so `grep` ended up searching for `"./test.log"` inside a directory named `"lit"`.
  2. Because `2>/dev/null` hid `grep`'s real error message, it silently fell back to `"no matching .log files found"`, which hid the swapped arguments at first.
- **Why / Takeaway:**
  - `grep -l` prints **only the filenames** containing a match instead of every matching line, and returns exit code `1` when nothing matches—so `|| echo ...` is essential under `set -e`.
  - Always double-check positional parameter order (`$1` vs `$2`) between the function definition and the function call, and remember `2>/dev/null` hides syntax/path errors while debugging.


## Level 9: Real-Time Directory Monitoring with `inotifywait` & `while read`
- **What happened (3 hurdles before getting it clean):**
  1. The reference solution used macOS's `fswatch`, which wasn't available on Ubuntu EC2—installed `inotify-tools` to use Linux's native `inotifywait` instead.
  2. Missed a space between `--format '%w%f'` and `Arena`, causing `inotifywait` to treat them as one string and fail with `No files specified to watch!`.
  3. Put an accidental space in `date + '%Y-%m-%d %H:%M:%S'` inside the `if` branch, which would break under `set -e`, and initially forgot to call the function at the bottom of the script.
- **Why / Takeaway:**
  - `inotifywait -m -r -e create,modify,delete --format '%w%f'` streams clean file paths continuously into a `| while read -r event` loop without burning CPU.
  - Checking `[[ -e "$event" ]]` inside the loop cleanly separates creation/modification (file still exists on disk) from deletion (file is gone), and `>>` appends timestamped logs without overwriting history.

## Level 10 (Boss Battle 2): Nested Loops, Random Ranges & Selective File Moving
- **What tripped me up:**
  1. In nested loops, the inner counter needs to start at `1` (`j=1`) instead of `$i`, and print `$j` (line number) instead of `$i` (file number).
  2. `if` checks command exit statuses directly (`if grep -q ...`), not inside `[[ ... ]]` (which is only for string/number/file tests).
  3. Running `mv "$parent_dir"/*.txt` inside a single `if` moves **all** files if even one matches—looping `for file in "$parent_dir"/*.txt` isolates each file so only matching ones get moved.
  4. Putting an `else` inside the `for` loop prints the "not found" message once per file (5 times) instead of once overall, and `grep -l` prints the filename a second time alongside `echo` compared to silent `grep -q`.
- **Why / Takeaway:**
  - `$((RANDOM % 11 + 10))` maps random integers cleanly into the `[10, 20]` range, and pairing `for file in dir/*.txt` with `if grep -q` is the standard Bash pattern for conditional file routing. 

## Level 11: Automated Disk Space Report (`du`, `awk`, Numeric Comparisons)
- **What tripped me up:**
  1. Left a space after `=` without command substitution (`local disk_usage= du ...`), which left the variable empty and printed `du` directly to stdout instead of capturing it in `$(...)`.
  2. Forgot `[[ ... ]]` and `;` around `-gt` (`if $disk_usage -gt $threshold then`)—unlike commands like `grep`, numeric comparison operators require test brackets `[[ ... ]]` and a separator before `then`.
  3. Switched from `du -sm` (megabytes) to `du -sk` (kilobytes) so small test directories show clear integer differences against the threshold.
- **Why / Takeaway:**
  - `du -sk "$dir" | awk '{print $1}'` extracts a clean integer size for a directory, and `[[ $disk_usage -gt $threshold ]]` handles integer threshold checks cleanly inside Bash functions.

## Level 12: Configuration File Parser (`IFS` & `while read`)
- **What tripped me up:**
  1. Initially wrote `/config.txt` with a leading slash, which points to the root filesystem `/` instead of the current working directory (`./config.txt` or `"$file_path"`).
  2. Real config files often include blank lines or `#` comments, which print stray `=` signs unless skipped inside the loop.
- **Why / Takeaway:**
  - Setting `IFS='='` scoped directly to `while IFS='=' read -r key value` splits each `KEY=VALUE` line into two clean variables without altering global shell behavior, and `[[ -z "$key" || "$key" == \#* ]] && continue` safely filters out empty lines and comments.

## Level 13: Backup Script with Rotation (`cp -r`, `ls -1t`, `tail -n +6`, `xargs`)
- **What tripped me up:**
  1. Passed three space-separated paths to `cp -r` (`"$to_backup" "$backup_dir" backup_...`) instead of joining the destination directory and timestamped folder name into one path (`"$backup_dir/backup_..."`).
  2. Put an accidental space after `+` in `date + '%Y-%m-%d_%H-%M-%S'` and forgot `mkdir -p "$backup_dir"` before copying.
  3. Learned why `${1:-Arena}` (default parameter expansion) prevents `set -u` (`unbound variable`) crashes when running scripts without arguments while keeping them reusable.
- **Why / Takeaway:**
  - `ls -1t "$backup_dir" | tail -n +6 | xargs -I {} rm -rf "$backup_dir/{}"` lists backups newest-first, skips the top 5, and safely deletes any older backups to cap disk usage.

## Level 14: User-Friendly Menu Script (`while true`, `read -rp`, `case`)
- **What tripped me up:**
  1. Placed `$` in front of the variable name during declaration (`local $user_entry`) and input capture (`read -rp "..." $user_entry`). In Bash, omit `$` when naming/writing to a variable, and use `$` only when reading its value (`"$user_entry"`).
  2. Forgot to wrap the menu prompt and `case` block inside a `while true; do ... done` loop, which caused the script to exit after a single choice instead of looping until option `4` (`exit 0`).
- **Why / Takeaway:**
  - Combining `while true`, `read -rp`, and `case "$choice" in ... esac` is the cleanest pattern for building persistent, interactive CLI menus in Bash.

## Level 15: Boss Battle 3 — Interactive System Admin Menu + Backup Rotation + Config Parser
- **What tripped me up:**
  1. Initially omitted `exit 0` inside option `5)`, which kept the `while true` menu looping instead of exiting.
  2. Forgot to close the `menu_with_backup` function with `}` and invoke it at the bottom of the script.
  3. Under `set -e`, redirecting from a missing `settings.conf` in option `4)` aborted the script immediately until the config file was created (or guarded with `[[ -f "settings.conf" ]]`).
- **Why / Takeaway:**
  - Combined `while true`, `read -rp`, `case ... esac`, `IFS='='` config parsing, and `ls -1t | tail -n +4 | xargs -I {} rm -rf` backup rotation (keeping the last 3 copies) into a single reusable CLI administration tool.
