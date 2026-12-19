# 03 - Functions, User Input, Data Validation & Piping

## Key Concepts

- **Functions:** Reusable mini-programs defined once and called by name whenever needed. Use `local` inside functions so variables stay scoped to the function and don't leak into or overwrite global script variables.
- **Special Positional Parameters:**
  - `$0` - Script name
  - `$#` - Total number of arguments passed
  - `$1`, `$2`, ... - Individual arguments
  - `"$@"` - All passed arguments (preserving boundaries)
- **User Input (`read`):** Accepts interactive input from the terminal (similar to `cin >>` in C++). Functions can accept either a CLI argument or fall back to prompting with `read` when `$# -eq 0`.
- **Handling Bad Data (Validation vs. Sanitisation):** Bad or unexpected input can cause silent anomalies, crashes, or misleading exit codes.
  - **Validation:** Check input (e.g., with `if` and regex `=~`) and reject invalid data with feedback and a non-zero exit/return code (`return 1`).
  - **Sanitisation:** Clean or normalize input so it matches the expected format without rejecting it outright.
- **Piping Inside Functions:** Pass the stdout of one command into the stdin of another (`cmd1 | cmd2`) and capture results using command substitution `$(...)`.

## Commands

- `local var="$1"` - Declare a function-scoped variable
- `read var` - Read user input from stdin into a variable
- `return 0` / `return 1` - Return success (`0`) or failure (`1`) from a function
- `$?` - Read the exit/return status of the most recently executed command or function
- `[[ "$val" =~ ^[0-9]+$ ]]` - Match a value against an extended regular expression in Bash

## Examples

### Functions, Parameters & Interactive Fallback (`read`)
```bash
#!/bin/bash

greet() {
    local name
    if [ "$#" -eq 0 ]; then
        echo "What's your name?"
        read -r name
    else
        name="$1"
    fi
    echo "Hello, $name!"
}

greet "Abdullah"
```

### Input Validation with Regex & Return Codes
```bash
#!/bin/bash

validate_age() {
    local age="$1"

    # Reject non-numeric input
    if [[ ! "$age" =~ ^[0-9]+$ ]]; then
        echo "Please provide a valid numeric age."
        return 1
    fi

    # Enforce minimum age requirement
    if (( age <= 18 )); then
        echo "Must be older than 18 years old."
        return 1
    fi

    echo "Congrats, eligible!"
    return 0
}

echo "Please enter your age:"
read -r user_age

validate_age "$user_age"
exit_code=$?

if [[ "$exit_code" -ne 0 ]]; then
    echo "Result: You are not eligible."
else
    echo "Result: You are eligible."
fi
```

### Piping Inside Functions
```bash
#!/bin/bash

get_file_count() {
    local directory_path="$1"
    local file_count
    file_count=$(ls "$directory_path" | wc -l)
    echo "Number of items in $directory_path is $file_count"
}

search_logs() {
    local search_term="$1"
    grep "$search_term" ./logs.txt | awk '{print $2}'
}

get_file_count "./"
```

## Real-World Gotchas & Patterns (From Bash Battle Arena)

- **No `$` when declaring or capturing a variable:** Write `local choice` and `read -rp "Enter choice: " choice` — only prepend `$` when **reading** the value (`"$choice"`).
- **Functions have isolated `$1` and `local` scopes:**
  - A `local` variable declared inside a function does **not** exist outside it.
  - `$1` inside a function is the *function's* first argument, not the script's—bridge CLI args safely using `"${1:-}"` (or a default like `"${1:-Arena}"`) so `set -u` doesn't abort before your validation runs.
- **Check empty strings with `-z`:** Use `[[ -z "$file_name" ]]` instead of `-eq " "` (which compares integers against a space character).
- **Clean line counts with `wc -l < "$file"`:** Redirecting via `<` outputs just the integer count (`4`) instead of `4 filename.txt`, making it clean to capture in variables.

## What I Learned

Breaking scripts into modular functions with `local` variables keeps code clean and maintainable. Always validate user input before acting on it and return explicit status codes (`0` vs. `1`), because callers and CI/CD pipelines rely on exit codes to know whether a step succeeded.
