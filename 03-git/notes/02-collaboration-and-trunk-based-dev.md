# 02 - Collaboration, Pull Requests & Trunk-Based Development

## Key Concepts

### Forks & Pull Requests (PRs)
- **Forks:** Used in open-source or external contributions where you do not have direct write access to the upstream repo; you fork, push changes to your own copy, and open a PR back to the upstream repository.
- **Pull Requests:** Gatekeeper for code quality—enables peer code reviews, automated CI checks, and architectural discussion before merging into protected branches.

### Standard Team Collaboration Workflow
1. Sync `main` locally before starting new work.
2. Create a descriptive, focused feature branch (e.g., `feat/user-auth`).
3. Make small, atomic commits and push the branch with upstream tracking.
4. Open a Pull Request, assign reviewers, and link relevant **GitHub Issues / Projects / Discussions** for traceability.
5. Resolve merge conflicts and address review feedback before merging.

### Trunk-Based Development
- All developers integrate small, frequent updates directly into `main` (the trunk) or via very short-lived feature branches (hours to 1–2 days max).
- Relies heavily on **automated CI testing gates** and **feature flags** to keep `main` always deployable.
- Eliminates long-lived branch "merge hell" and is standard practice in high-velocity engineering orgs (e.g., Google, Meta).

## Commands

- `git switch main && git pull` - Sync your local `main` branch with remote before branching
- `git switch -c feat/<name>` - Create and switch to a new descriptive feature branch
- `git push -u origin feat/<name>` - Push the new branch and set upstream tracking

## Examples

```bash
# Start a clean feature branch from up-to-date main
git switch main
git pull origin main
git switch -c feat/add-about-page

# Commit focused changes and push for Pull Request review
git add about.md
git commit -m "feat: add about page"
git push -u origin feat/add-about-page
```

## What I Learned

Short-lived branches, focused Pull Requests, and Trunk-Based Development paired with CI gates keep `main` continuously deployable and prevent painful multi-week merge conflicts.
