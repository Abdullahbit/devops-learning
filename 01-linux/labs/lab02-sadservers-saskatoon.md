# Lab: SadServers — "Saskatoon": Counting IPs

## Objective

Analyze a web server log file (`access.log`) to find the IP address that made the highest number of requests (482 requests), save that IP to `/home/admin/highestip.txt`, and verify the result against the target SHA-1 checksum (`6ef426c40652babc0d081d438b9f353709008e93`).

- **Scenario:** [SadServers — Saskatoon](https://sadservers.com/scenario/saskatoon)

## Commands Used

```bash
# Step-by-step pipeline breakdown:
# 1. Extract the 1st column (client IP address) from each log line
# 2. Sort IPs alphabetically so duplicates are grouped together
# 3. Count consecutive duplicate occurrences (-c)
# 4. Sort numerically in descending order (-nr) so the highest count is first
# 5. Take the top result (head -1)
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -1

# Extract only the IP address (2nd field after `uniq -c`) and write cleanly to file
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -1 | awk '{print $2}' > /home/admin/highestip.txt

# Verify solution using SHA-1 checksum
sha1sum /home/admin/highestip.txt
```

## Output

- Top IP appeared **482 times** in `access.log`.
- `sha1sum /home/admin/highestip.txt` matched the expected verification hash:
  ```text
  6ef426c40652babc0d081d438b9f353709008e93  /home/admin/highestip.txt
  ```

## Challenges

- **`uniq -c` requires sorted input:** Running `uniq -c` directly on `access.log` won't aggregate non-adjacent occurrences of the same IP—sorting before `uniq -c` is mandatory.
- **Numerical vs. alphabetical sorting:** After `uniq -c`, the count is in column 1, so `sort -nr` (numerical, reverse) is needed to place the highest count (482) at the top before piping to `head -1`.
- **Clean output formatting:** The target file must contain only the IP address (without the `482` count prefix), and using `>` instead of `>>` prevents accidental duplicate lines if re-run.

## What I Learned

- `awk '{print $1}' | sort | uniq -c | sort -nr | head -n` is a classic, reusable DevOps one-liner for rapid log analysis (finding noisy clients, DDoS sources, or top endpoints).
- `sha1sum` lets you verify exact file contents cleanly without exposing the answer.
