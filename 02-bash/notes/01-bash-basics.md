# 01 - Bash Basics: Scripts, Variables, Parameters & Arithmetic

## Key Concepts

- **Writing Your First Script:** Create a `.sh` file (`touch script.sh`), add the shebang boilerplate at line 1, write your commands, and mark it executable with `chmod +x`. Run it via `./script.sh` (or `bash script.sh` when invoking the interpreter explicitly).
- **Shebang (`#!/bin/bash`):** A directive on the first line telling the OS which interpreter/shell should execute the script.
- **Comments:** Document intent and foster collaboration.
  - Single-line comment: `# comment`
  - Multi-line comment: `: ' ... '`
- **Running Scripts from Anywhere (`PATH`):** Moving an executable script into a directory listed in `$PATH` (most commonly `/usr/local/bin`) lets you run it globally from any directory without typing `./`.
- **Variables:** Containers that store and manipulate dynamic data. Assign with `name="value"` (**no spaces around `=`**) and reference with `$name` (use double quotes `"$name"` for variable interpolation inside strings).
- **Positional Parameters:** Command-line inputs passed when executing a script (`$1`, `$2`, `$3`, etc., and `"$@"` for all arguments). Avoids hardcoding values and makes scripts reusable.
- **Arithmetic Expansion (`$(( ... ))`):** Performs integer math inside Bash, working cleanly with both variables and positional parameters.

## Commands

- `touch <script.sh>` - Create a new empty script file
- `chmod +x <script.sh>` - Grant execute permission to a script
- `./<script.sh>` - Execute a script in the current directory using its shebang
- `echo "$PATH"` - View directories the shell searches for executable commands
- `sudo mv <script.sh> /usr/local/bin/` - Make a script runnable globally from any directory

## Examples

### Basic Script with Shebang, Comments & Variables
```bash
#!/bin/bash

# Single-line comment: greet a user using a variable
: '
Multi-line comment:
Demonstrates variable assignment and string interpolation.
'

name="Abdullah"
echo "Hello, $name!"
```

### Positional Parameters & Arithmetic Expansion
```bash
#!/bin/bash

# Usage: ./arithmetic.sh 5 2
num1="$1"
num2="$2"

echo "All arguments passed: $@"
echo "Sum: $((num1 + num2))"
echo "Difference: $((num1 - num2))"
echo "Product: $((num1 * num2))"
```

### Running a Script from Anywhere
```bash
echo "$PATH"
chmod +x greet.sh
sudo mv greet.sh /usr/local/bin/
greet.sh
```

## Real-World Gotchas & Patterns (From Bash Battle Arena)

- **Separate commands on their own lines:** Putting `mkdir -p Arena` and `touch ...` on the same line without `;` or a newline makes `mkdir` treat `touch` and the filenames as directory names.
- **`&&` chains commands, not arguments:** Write `ls Battlefield Archive` (space-separated arguments), not `ls Battlefield && Archive` (which tries to execute `Archive` as a command).
- **Quoting paths with wildcards:** Quote the directory variable so spaces don't break, but keep the glob **outside** quotes so Bash expands it: `"$dir"/*.txt` (not `"$dir/*.txt"` and not `*.txt "$dir"`).
- **No spaces in `date` format flag:** Write `date +'%Y-%m-%d_%H-%M-%S'` (an accidental space after `+` breaks the command under `set -e`).
- **Random number in a range (`[min, max]`):** Use `$((RANDOM % 11 + 10))` to generate a random integer between `10` and `20`.
- **No `\n` needed with `echo`:** `echo` appends a newline automatically; an unquoted `\n` after `echo "$var"` prints a literal `n`.

## What I Learned

A clean Bash script starts with `#!/bin/bash`, clear comments, and `chmod +x`. Replacing hardcoded values with variables, positional parameters (`$1`, `$2`, `"$@"`), and `$(( ... ))` arithmetic turns one-off commands into reusable CLI tools that can be placed in `/usr/local/bin` to run from anywhere.
