# 04 - Error Handling, Exit Codes & Debugging

## Key Concepts

- **Error Handling:** Anticipating failure points (such as division by zero, missing files, or missing dependencies) and failing cleanly with clear messages instead of letting a script crash or continue in a broken state.
- **Exit Codes (`$?`):** Every Linux command returns a numeric exit status:
  - `0` = success
  - Non-zero (`1`–`255`) = failure / error
  - `$?` holds the exit code of the most recently executed foreground command.
- **File Existence Checks:** Use `-f` to check whether a regular file exists (`-d` for directories) before attempting to read or process it.
- **Bash Strict Mode & Debugging (`set`):**
  - `set -e` (`set -o errexit`): Exit immediately if any command returns a non-zero exit code.
  - `set -u` (`set -o nounset`): Treat referencing an uninitialized variable as an error and stop execution.
  - `set -x`: Print each command (with expanded variables) to the terminal as it executes—invaluable for debugging. Use `set +x` to turn tracing back off for a specific section.
  - `set -o pipefail`: Make a pipeline return the exit status of the last command in the pipe that failed (instead of only checking the rightmost command).
  - **Production Best Practice:** Combine them at the top of scripts as `set -euo pipefail` (and add `-x` temporarily when debugging).

## Commands

- `echo $?` - Display the exit code of the previous command
- `command -v <binary> >/dev/null 2>&1` - Check whether a required CLI tool is installed
- `[[ -f "$FILE" ]]` - Check if a regular file exists
- `set -e` / `set -o errexit` - Stop script on first failing command
- `set -u` / `set -o nounset` - Stop script on unset/uninitialized variable
- `set -x` / `set +x` - Enable / disable command execution tracing
- `set -o pipefail` - Propagate errors inside command pipelines

## Examples

### Guarding Against Invalid Operations & Missing Files
```bash
#!/bin/bash

# Prevent division by zero
num1=10
num2=0

if [[ "$num2" -eq 0 ]]; then
    echo "Error: division by 0 is not allowed."
    exit 1
fi

result=$((num1 / num2))
echo "Result is: $result"
```

```bash
#!/bin/bash

# Check if a file exists before using it
FILE="/nonexistent"

if [[ -f "$FILE" ]]; then
    echo "File exists."
else
    echo "File does not exist."
fi
```

### Checking Required Dependencies via Exit Codes
```bash
#!/bin/bash

command -v git >/dev/null 2>&1
if [[ $? -ne 0 ]]; then
    echo "git is not installed. Please install it."
    exit 1
else
    echo "git is installed."
fi
```

### Strict Mode & Targeted Debugging
```bash
#!/bin/bash
set -euo pipefail

# Targeted debug tracing for a specific block
set -x
x=10
y=20
z=$((x + y))
echo "z = $z"
set +x

# With pipefail, this fails even though grep would otherwise mask cat's error:
# cat nonexistentfile | grep "something"
```

## Real-World Gotchas & Patterns (From Bash Battle Arena)

- **Always place `set -euo pipefail` at the top of the script** (right below `#!/bin/bash`), never buried inside a single function.
- **Make commands idempotent instead of dropping `set -e`:** Plain `mkdir Backup` crashes on the second run (`File exists`) under `set -e`; use `mkdir -p Backup` so scripts can be re-run safely.
- **Avoid `unbound variable` crashes on optional CLI arguments:** Use parameter expansion defaults like `"${1:-}"` or `"${1:-Arena}"` before validating with `[[ -z ... ]]`.
- **Handle expected non-zero exit codes with `||`:** Commands like `grep` (no match) or globs with no `.txt` files return exit code `1` and will trigger `set -e` unless handled with `|| echo "No matches found"`.
- **Watch out for `2>/dev/null` while debugging:** Silencing `stderr` hides real bugs (like swapped `$1`/`$2` arguments or typos in paths). Temporarily remove `2>/dev/null` when a command isn't behaving as expected!

## What I Learned

By default, Bash keeps running even after a command fails or a variable is misspelled—which is dangerous in DevOps automation. Using explicit checks (`[[ -f ... ]]`, `command -v`, `$?`) alongside `set -euo pipefail` ensures scripts fail fast and predictably, while `set -x` / `set +x` lets you debug specific sections cleanly.
