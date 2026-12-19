# 02 - Bash Scripting

Automate everything. This folder documents my study guides from the CoderCo Bash Scripting module (Lessons 1–35) and my hands-on **Bash Battle Arena (Levels 1–15)** scripts built and tested on an AWS EC2 Ubuntu instance.

## Completed Notes

- [01 - Bash Basics: Scripts, Variables, Parameters & Arithmetic](./notes/01-bash-basics.md)
- [02 - Control Flow: Conditionals & Loops](./notes/02-control-flow.md)
- [03 - Functions, User Input, Data Validation & Piping](./notes/03-functions-and-input.md)
- [04 - Error Handling, Exit Codes & Debugging](./notes/04-error-handling-and-debugging.md)
- [05 - Environment Variables, File I/O & Checksums](./notes/05-environment-and-file-io.md)

## Completed Projects

- [Bash Battle Arena (Levels 1–15)](./projects/bash-battle-arena/README.md) — Progressive automation & sysadmin scripts
  - [Mistakes & Lessons Learned](./projects/bash-battle-arena/LESSONS_LEARNED.md) — Raw debugging log across all 15 levels

## Folder Structure

```
02-bash/
├── notes/       # Structured study guides (Lessons 1–35 + real-world gotchas)
├── labs/        # Completed lab exercises & challenges
└── projects/    # Hands-on Bash automation projects (Bash Battle Arena)
```

## Key Learnings

- **Strict mode & idempotency:** Always start scripts with `set -euo pipefail` at the top, use `mkdir -p` so re-runs don't crash, and pass optional CLI args with `${1:-default}` so `set -u` doesn't fail before validation.
- **Test operators & quoting:** `-eq` is strictly for integers, `==`/`-z` for strings, `-f`/`-d`/`-e` for filesystem checks, and `if grep -q ...` tests command exit codes directly without `[[ ... ]]`. Keep directory variables quoted while leaving globs unquoted (`"$dir"/*.txt`).
- **Safe file & config processing:** Use `while IFS= read -r line; do ... done < "$file"` instead of `cat | while` (avoids subshell variable loss) and `IFS='='` with comment/blank filtering for `KEY=VALUE` config parsers.
- **Practical sysadmin automation:** Built real-time directory monitoring (`inotifywait`), disk threshold alerts (`du -sk | awk`), backup rotation (`ls -1t | tail -n +N | xargs`), and interactive CLI menus (`while true` + `read -rp` + `case`).

## Challenge Overcome

Early in Bash Battle Arena (Levels 3–6), `set -euo pipefail` repeatedly exposed subtle habits: referencing `$1` without passing it into a function's isolated scope, using `-eq` on file paths instead of `-f`, forgetting `-p` on `mkdir`, and silencing real errors with `2>/dev/null`. Instead of turning off strict mode, I learned to write idempotent, properly quoted functions with `${1:-}` defaults and explicit `||` fallbacks.

## Why Bash Matters in DevOps

Bash is the glue of Linux operations, CI/CD pipelines, container entrypoints, automated backups, log/disk monitoring, and rapid server troubleshooting. Being fluent in safe, fail-fast Bash scripts carries directly into Docker, AWS, Terraform, CI/CD, and Kubernetes.

## Resources

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [ShellCheck](https://www.shellcheck.net/) – Lint your scripts
