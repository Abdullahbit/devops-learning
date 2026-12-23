# 05 - Git Security & Secrets Hygiene

## Key Concepts

Securing credentials in Git requires **three layers of defense**—never assume deleting a leaked file in a follow-up commit makes it safe.

### Layer 1 — Prevention (Shift Left)
- Add `.env`, `*.pem`, `*.key`, and credential files to `.gitignore` from day one.
- Run local pre-commit security guards—such as **`git-secrets`**, **`TruffleHog`**, or **`detect-private-key`**—to block secrets before they ever enter a commit.

### Layer 2 — Incident Response (When a Leak Happens)
1. **Revoke & Rotate Immediately:** Automated bots scrape public GitHub repositories within minutes. Deleting a secret from Git does **not** make it safe—invalidate and rotate the compromised key *first*.
2. **Scrub Git History:** Deleting the file in a new commit leaves the secret readable in older commits. Permanently purge it from the entire commit history using **`git filter-repo`** (or **BFG Repo-Cleaner**), then force-push the cleaned history.

### Layer 3 — Continuous Auditing
- Periodically inspect `git log` for unexpected commits or suspicious activity.
- Enable automated repository secret scanning and push protection (e.g., **GitHub Secret Scanning**).

## Commands

- `git filter-repo --path .env --invert-paths` - Strip `.env` from every commit in repository history
- `git push --force --all` - Overwrite remote branch history after scrubbing a leaked secret
- `git log --stat` - Audit commit history and modified files

## Examples

```bash
# Emergency response after accidentally pushing a secret:
# Step 1: IMMEDIATELY revoke & rotate the exposed key in AWS/GitHub/DB!

# Step 2: Purge the file from all Git history using git filter-repo
git filter-repo --path secrets.env --invert-paths

# Step 3: Force-push rewritten history (coordinate with teammates first!)
git push --force --all
git push --force --tags
```

## What I Learned

Once a secret hits a public Git remote, consider it compromised immediately. Prevention via `.gitignore` + pre-commit secret scanners (`TruffleHog`, `git-secrets`, `detect-private-key`) is always cheapest; if a leak happens anyway, always **revoke and rotate first**, then scrub history with `git filter-repo`.
