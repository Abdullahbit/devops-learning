# 02 - Bash Scripting

Automate everything. This folder documents my notes and examples from the CoderCo Bash Scripting module (Lessons 1–35), covering script fundamentals, control flow, modular functions, strict error handling, file I/O, and integrity verification.

## Completed Notes

- [01 - Bash Basics: Scripts, Variables, Parameters & Arithmetic](./notes/01-bash-basics.md)
- [02 - Control Flow: Conditionals & Loops](./notes/02-control-flow.md)
- [03 - Functions, User Input, Data Validation & Piping](./notes/03-functions-and-input.md)
- [04 - Error Handling, Exit Codes & Debugging](./notes/04-error-handling-and-debugging.md)
- [05 - Environment Variables, File I/O & Checksums](./notes/05-environment-and-file-io.md)

## Folder Structure

```
02-bash/
├── notes/       # Structured study guides covering lessons 1–35
├── labs/        # Completed lab exercises
└── projects/    # Hands-on Bash automation projects
```

## Key Skills Practiced

- Writing executable scripts with shebangs, variables, positional parameters (`$1`, `"$@"`), and `$(( ... ))` arithmetic
- Building decision logic and loops (`if`/`elif`/`else`, `while`, `for`, `break`, `continue`)
- Modularizing scripts with `local` function variables, `read` input, regex validation, and explicit return codes
- Enforcing fail-fast execution with `set -euo pipefail`, exit codes (`$?`), and targeted debugging (`set -x`/`set +x`)
- Safely reading files (`while IFS= read -r` vs. `cat | while` subshells), managing `PATH`, and verifying file integrity (`sha256sum`)

## Resources

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [ShellCheck](https://www.shellcheck.net/) – Lint your scripts
