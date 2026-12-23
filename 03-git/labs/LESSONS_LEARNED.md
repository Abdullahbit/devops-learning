# Git Module — Mistakes & Lessons Learned

A raw log of hands-on troubleshooting moments and conceptual fixes from working through the `git-lab/` workflows and `pre-commit` automation on an AWS EC2 Ubuntu instance.

---

## 1. Nested `.git` Repo & Ghost Gitlink (`new file: ./`)
- **Mistake:** Ran `git init` inside `03-git/labs/git-lab` (which was already inside the `devops-learning` repo) and staged it. Pushing failed because the inner repo had no remote, and even after deleting `git-lab/.git`, `git status` still showed `new file: ./` as an embedded Gitlink.
- **Fix & Lesson:** Only run `git init` once at the repository root. To recover from an accidentally staged nested repo without deleting files, remove the inner `.git`, clear the cached Gitlink from the index, and re-add normally:
  ```bash
  rm -rf git-lab/.git
  git rm --cached -f git-lab
  git add git-lab
  ```

## 2. Divergent Branches Blocked by Unstaged Changes
- **Mistake:** Local `main` diverged from `origin/main` while an unrelated file (`level01.sh`) had unstaged edits, causing `git pull --rebase` to abort to protect uncommitted work.
- **Fix & Lesson:** Use `git pull --rebase --autostash origin main` to temporarily stash unstaged edits, replay local commits cleanly on top of remote changes, and automatically restore the unstaged work afterward.

## 3. Stuck Interactive Rebase (`rebase-i 1/3`) & Todo Typo
- **Mistake:** Hit a `both added` conflict during `git rebase -i`, opened another branch while still mid-rebase, and misspelled `squash` as `sqaush` inside `git-rebase-todo`.
- **Fix & Lesson:** Always check `git status` first when Git behaves unexpectedly. Resolve rebase conflicts with `git add <file>` followed by `git rebase --continue` (not `git commit`), use shorthand `s` to avoid typos, or bail out cleanly anytime with `git rebase --abort`.

## 4. Empty Cherry-Pick (`cherry-pick is now empty`)
- **Mistake:** Tried to cherry-pick a commit hash that already existed in `main` (while `hotfix.txt` had not actually been committed on `feature-cherry`).
- **Fix & Lesson:** Always verify the commit exists with `git log -n 2 --oneline` on the source branch before switching and cherry-picking; abort stuck empty picks cleanly with `git cherry-pick --abort`.

## 5. `pre-commit` Failures: Missing Binaries & Auto-Stash Rollbacks
- **Mistake:** Terraform hooks failed because `terraform` and `tflint` were not installed in `PATH`, and `end-of-file-fixer` rolled back its own fix because `app.txt` had **both** staged and unstaged changes at the same time.
- **Fix & Lesson:** `pre-commit` can only execute tools already installed in `PATH`. It automatically stashes unstaged changes before running hooks because linters read files directly from disk—stashing ensures hooks validate **only** what is staged without losing work in progress. Fully stage or discard partial edits on a file before committing when auto-fixers modify it.

## 6. Conceptual Clarifications
- **Sparse Checkout vs. Branching:** Sparse checkout is **not** a branch or pointer—it is strictly a local directory filter that works on any branch.
- **Kubernetes Self-Healing:** When an app instance fails in a cluster, Kubernetes does *not* provision a new server—it schedules a new **container/pod** on an existing healthy **node** to match the Desired State stored in Git.
