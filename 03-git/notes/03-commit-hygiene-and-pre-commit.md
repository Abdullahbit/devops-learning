# 03 - Commit Hygiene, `.gitignore` & Pre-Commit Automation

## Key Concepts

### Commit Hygiene & `.gitignore`
- Keep commits **atomic** (one logical change per commit) with clear conventional prefixes (`feat:`, `fix:`, `chore:`, `hotfix:`).
- Configure `.gitignore` from day one to exclude secrets, OS artifacts, and build outputs (`.env`, `.DS_Store`, `node_modules/`, `.terraform/`).
- Maintain a trailing newline at the end of files for clean Git diffs.

### Git Hooks: Native `.git/hooks/` vs. `pre-commit` Framework
- **Native Git Hooks (`.git/hooks/`):** Built-in shell scripts (`pre-commit`, `post-commit`, `pre-push`) triggered automatically on Git events.
  - **Limitation:** `.git/` is never tracked or pushed to GitHub, so native hooks cannot be shared automatically across a team.
- **`pre-commit` Framework (or Husky for JS/TS):** Defines community hooks inside a version-controlled **`.pre-commit-config.yaml`** file at the repo root so every developer runs identical checks locally before committing.
- **Common Checks & CI Mirroring:** Run formatting (`terraform fmt`, `end-of-file-fixer`, `trailing-whitespace`), linting (`check-yaml`, `tflint`), large-file blockers, and secret scanners locally **and** mirror them in CI pipelines as a non-bypassable safety net.
- **How `pre-commit` Handles Unstaged Edits:** Because linters inspect files directly on disk, `pre-commit` temporarily auto-stashes unstaged edits before running hooks so checks only validate staged changes. If a file has both staged and unstaged edits and an auto-fixer modifies it, `pre-commit` may roll back the fix—fully stage or discard partial edits before committing.

## Commands

- `pip install pre-commit` - Install the `pre-commit` framework (or `brew install pre-commit` on macOS)
- `pre-commit install` - Wire `.pre-commit-config.yaml` into your local `.git/hooks/pre-commit`
- `pre-commit run --all-files` - Run all configured hooks manually across the entire repository

## Examples

```yaml
# Example .pre-commit-config.yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.6.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: detect-private-key
```

```bash
# Install and activate hooks in a repo
pip install pre-commit
pre-commit install
```

## What I Learned

Relying on manual discipline for formatting, linting, and secret checks doesn't scale across a team. Sharing hooks through `.pre-commit-config.yaml` (remembering that local binaries like `terraform`/`tflint` must exist in `PATH`) and mirroring them in CI catches issues before they ever reach `main`.
