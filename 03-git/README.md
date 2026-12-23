# 03 - Git & GitHub

Version control is a non-negotiable DevOps skill. This folder documents my advanced Git & GitHub notes, hands-on branching/recovery labs (`git-lab/`), and real troubleshooting takeaways built on an AWS EC2 Ubuntu instance.

## Completed Notes

- [01 - Merging, Rebasing & Undoing Changes](./notes/01-merging-rebasing-and-undoing.md)
- [02 - Collaboration, Pull Requests & Trunk-Based Development](./notes/02-collaboration-and-trunk-based-dev.md)
- [03 - Commit Hygiene, `.gitignore` & Pre-Commit Automation](./notes/03-commit-hygiene-and-pre-commit.md)
- [04 - Git at Scale, Monorepos, Submodules vs. Subtrees & GitOps](./notes/04-git-at-scale-and-gitops.md)
- [05 - Git Security & Secrets Hygiene](./notes/05-git-security-and-secrets-hygiene.md)

## Completed Labs

- [Git Workflows Lab (`git-lab/`)](./labs/git-lab/README.md) — Merge conflict resolution, PR merges, `git revert`, interactive rebase/squash, and `git cherry-pick`
- [Mistakes & Lessons Learned](./labs/LESSONS_LEARNED.md) — Raw troubleshooting log covering Ghost Gitlinks, `--autostash`, stuck interactive rebases, and `pre-commit` auto-stash mechanics

## Folder Structure

```
03-git/
├── notes/       # 5 structured study guides covering advanced Git, scale & security
├── labs/        # Hands-on git-lab/ sandbox + LESSONS_LEARNED.md
└── projects/    # Git workflow projects
```

## Key Skills Practiced

- Safe history management (`git merge`, `git rebase -i`, `git stash`, `git restore`, `git reset`, `git revert`, `git cherry-pick`, `git reflog`)
- Team workflows: Pull Requests, resolving merge conflicts, Trunk-Based Development, and Conventional Commits
- Automation & security: `.pre-commit-config.yaml`, 3-layer secrets hygiene (`TruffleHog`, `git-secrets`, `git filter-repo`)
- Git at organizational scale: Monorepos, Sparse Checkout, Selective Builds, Git LFS, Submodules vs. Subtrees, Governance & GitOps (Kubernetes / Argo CD / Flux)

## Resources

- [Git Documentation](https://git-scm.com/doc)
- [GitHub Flow](https://docs.github.com/en/get-started/quickstart/github-flow)
- [pre-commit Framework](https://pre-commit.com/)
