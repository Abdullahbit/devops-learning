# 02 - Control Flow: Conditionals & Loops

## Key Concepts

- **`if`, `elif`, and `else` Statements:** Add decision-making logic to execute different code blocks based on conditions.
  - `elif` chains additional conditions when earlier checks are false (always followed by `then`).
  - `else` acts as the fallback block when no prior condition matches.
  - Spaces inside `[ ... ]` and lowercase keywords (`if`, `then`, `elif`, `else`, `fi`) are strictly required in Bash.
- **Nested `if` Statements:** Place an `if` block inside another `if` block to evaluate multi-level conditions.
- **Comparison & Logical Operators:**
  - Numeric comparisons: `-eq` (equal), `-ne` (not equal), `-lt` (less than), `-gt` (greater than), `-le` (less than or equal), `-ge` (greater than or equal)
  - String equality: `==`
  - Logical operators: `&&` (AND), `||` (OR)
- **`while` Loops:** Repeat a block of code as long as a condition evaluates to true (exit code `0`). Commonly controlled with a counter variable.
- **`for` Loops:** Iterate a known number of times using C-style counters, arrays (`"${array[@]}"`), or command output like `$(seq 1 5)`.
- **`break` and `continue`:**
  - `break` exits the entire loop immediately.
  - `continue` skips only the current iteration and moves to the next one.

## Commands

- `if [ <cond> ]; then ... elif [ <cond> ]; then ... else ... fi` - Conditional branching
- `while [ <cond> ]; do ... done` - Condition-controlled loop
- `for ((i=1; i<=5; i++)); do ... done` - C-style numeric loop
- `seq <start> <end>` - Generate a sequence of numbers
- `break` / `continue` - Exit a loop early or skip the current iteration

## Examples

### Conditionals (`if` / `elif` / `else` & Nested `if`)
```bash
#!/bin/bash

age=20
has_id=true

if [ "$age" -gt 18 ]; then
    echo "You are an adult."
    if [ "$has_id" == true ]; then
        echo "ID verified. Access granted."
    else
        echo "Please provide a valid ID."
    fi
elif [ "$age" -eq 18 ]; then
    echo "Just turned 18!"
else
    echo "You are under 18."
fi
```

### `while` Loop
```bash
#!/bin/bash

count=1
while [ "$count" -le 5 ]; do
    echo "Count: $count"
    ((count++))
done
```

### `for` Loops (C-Style, Arrays & `seq`)
```bash
#!/bin/bash

# C-style for loop
for ((i=1; i<=5; i++)); do
    echo "Number: $i"
done

# Looping through an array
fruits=("apple" "banana" "cherry")
for fruit in "${fruits[@]}"; do
    echo "Fruit: $fruit"
done

# Looping through a sequence
for number in $(seq 1 5); do
    echo "Sequence number: $number"
done
```

### `break` and `continue`
```bash
#!/bin/bash

# break stops the entire loop at 3
for ((i=1; i<=5; i++)); do
    if [ "$i" -eq 3 ]; then
        break
    fi
    echo "Break example: $i"
done

# continue skips only iteration 3
for ((i=1; i<=5; i++)); do
    if [ "$i" -eq 3 ]; then
        continue
    fi
    echo "Continue example: $i"
done
```

## Real-World Gotchas & Patterns (From Bash Battle Arena)

- **Know your comparison types:**
  - `-eq`, `-ne`, `-gt`, `-lt` → **integers only** (`[[ "$usage" -gt "$threshold" ]]`)
  - `==`, `!=`, `-z` → **strings in memory** (`[[ -z "$arg" ]]`)
  - `-f`, `-d`, `-e` → **actual files/directories on disk** (`[[ -f "$file_path" ]]`)
- **Direct command exit codes vs. `[[ ... ]]`:** `if` tests any command's exit code directly (`if grep -q "Victory" "$file"; then`) — do **not** wrap commands like `grep` inside `[[ ... ]]`.
- **Spaces around `[[` and `]]` are mandatory:** `[[` is a Bash keyword, not punctuation (`[[$var` glues into one invalid command name).
- **C-style `for` loop syntax:** Never put a variable name before `((` (`for ((i=1; i<=10; i++)); do`, not `for i ((...))`), and reset inner counters cleanly in nested loops (`j=1`).
- **Interactive CLI menu pattern (`while true` + `case`):** Wrap a `read -rp` prompt and `case "$choice" in ... esac` inside `while true; do ... done`, with an explicit `exit 0` option to break out cleanly:
  ```bash
  while true; do
      read -rp "Choose an option (1-4): " choice
      case "$choice" in
          1) df -h ;;
          2) uptime ;;
          4) exit 0 ;;
          *) echo "Invalid option." ;;
      esac
  done
  ```

## What I Learned

Conditionals (`if`/`elif`/`else`) and loops (`while`, `for`) are the core of Bash automation. Paying attention to Bash syntax rules—especially spaces around brackets `[ ... ]`, quoting variables, and knowing when to use `break` vs. `continue`—prevents subtle scripting bugs.
