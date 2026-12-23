# 01 - Merging, Rebasing & Undoing Changes

## Key Concepts

### Merging vs. Rebasing

| Aspect | `git merge` | `git rebase` |
| :--- | :--- | :--- |
| **History** | Preserves exact chronological history with a merge commit | Rewrites history into a clean, linear sequence (no merge commits) |
| **Safety** | Safe and non-destructive; ideal for collaboration | Rewrites commit hashes; dangerous on shared branches |
| **Best Use Case** | Integrating finished features into shared branches (`main`) where visibility matters | Cleaning up local feature branches and tidying PRs before merging |

- **Golden Rule:** Never rebase shared/public branches (`main`, `develop`, or any branch others have pulled) because rewriting history forces teammates into broken sync states.
- **Interactive Rebase & Squash (`git rebase -i`):** Combines messy work-in-progress commits into clean, logical commits before opening a PR.

### Stashing & Popping
Temporarily shelves uncommitted changes when you need to switch branches mid-task without making an incomplete commit.

### Undoing Local Changes (`restore`, `amend`, `reset`)
| Mode | Command | Effect on Commit | Effect on Changes |
| :--- | :--- | :--- | :--- |
| **Soft** | `git reset --soft HEAD~1` | Removes commit | Keeps changes **staged** |
| **Mixed** *(default)* | `git reset --mixed HEAD~1` | Removes commit | Keeps changes in working directory (**unstaged**) |
| **Hard** | `git reset --hard HEAD~1` | Removes commit | **Deletes all changes permanently** |

### Safe Undo in Production (`git revert`)
Creates a **new commit** that inverses the changes of a target commit without altering existing history. Safe for shared branches and production rollbacks because it preserves full auditability.

### Targeted Changes (`git cherry-pick`)
Copies a single specific commit from another branch and applies it onto your current branch (creating a **new commit hash** on the destination branch). Ideal for applying urgent hotfixes from a feature branch directly to `main` without merging unfinished work.

## Commands

- `git rebase -i HEAD~3` - Interactively squash (`s`), fixup (`f`), or reorder the last 3 local commits
- `git stash` / `git stash -u` - Save tracked (or tracked + untracked) local edits and clean the working tree
- `git stash list` / `git stash pop` / `git stash apply` - List, reapply & drop, or reapply & keep saved stashes
- `git restore <file>` - Discard unstaged edits in a file
- `git restore --staged <file>` - Unstage a file while keeping local edits
- `git commit --amend -m "<msg>"` - Fix the last local commit message or include newly staged files
- `git reset --soft|--mixed|--hard HEAD~1` - Move the current branch pointer back one commit
- `git revert <commit-id>` - Safely undo a commit on shared branches via a new inverse commit
- `git cherry-pick <commit-hash>` - Apply one specific commit onto the current branch
- `git log --oneline --graph --all` - Compact visual graph of branches and commit history
- `git reflog` - Track every local `HEAD` movement to recover "lost" commits even after `reset --hard`

## Examples

```bash
# Clean up the last 3 local commits before opening a PR
git rebase -i HEAD~3
# Mark the first commit as 'pick' (p) and subsequent ones as 'squash' (s) or 'fixup' (f)

# Fix a forgotten file in the last local commit
git add forgotten-file.txt
git commit --amend -m "feat: include missing config file"

# Safely roll back an accidental production commit
git revert HEAD
git revert <commit-id>

# Apply a single hotfix commit onto main
git switch main
git cherry-pick <commit-hash>

# Pull remote changes cleanly while preserving unstaged local work
git pull --rebase --autostash origin main
```

## What I Learned

Knowing when to rewrite history locally (`rebase -i`, `amend`, `reset`) versus when to preserve shared history (`merge`, `revert`) is the line between safe solo tinkering and real team collaboration—and `git reflog` is your local safety net whenever things go sideways.
