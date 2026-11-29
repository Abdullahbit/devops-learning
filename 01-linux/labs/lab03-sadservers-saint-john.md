# Lab: SadServers — "Saint John": What Is Writing to This Log File?

## Objective

Identify the background process continuously writing to `/var/log/bad.log` on a Linux server and terminate it so the log file stops growing.

- **Scenario:** [SadServers — Saint John](https://sadservers.com/scenario/saint-john)

## Commands Used

```bash
# 1. Confirm the log file is actively growing
ls -lh /var/log/bad.log
tail -f /var/log/bad.log

# 2. Identify which process currently has /var/log/bad.log open for writing
sudo lsof /var/log/bad.log
# (Alternative: sudo fuser -v /var/log/bad.log)

# 3. Inspect the offending process details (PID, command, parent)
ps -fp <PID>

# 4. Terminate the process cleanly (or force-kill with -9 if it ignores SIGTERM)
sudo kill <PID>

# 5. Verify no process holds the file open anymore and the file size stopped increasing
sudo lsof /var/log/bad.log
ls -lh /var/log/bad.log
```

## Output

- `lsof /var/log/bad.log` revealed the active process (PID and command, e.g., a running script/process holding a write file descriptor open on `/var/log/bad.log`).
- After terminating the process with `kill <PID>`, `lsof /var/log/bad.log` returned empty and the log file stopped growing.

## Challenges

- Standard `ps aux` alone shows many running processes without immediately linking a process to a specific open file. Using `lsof` (List Open Files) directly maps a target file path to the exact PID writing to it.
- Always check with `sudo` when inspecting system-level files under `/var/log/`, since non-root `lsof` hides processes owned by other users.

## What I Learned

- `lsof <filepath>` is one of the fastest Linux troubleshooting tools when a disk is filling up from a runaway log file or when a file is locked by an unknown process.
- Prefer `kill <PID>` (`SIGTERM`) first so a process can shut down gracefully, falling back to `kill -9 <PID>` (`SIGKILL`) only if needed.
