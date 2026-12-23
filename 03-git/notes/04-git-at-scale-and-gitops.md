# 04 - Git at Scale, Monorepos, Submodules vs. Subtrees & GitOps

## Key Concepts

### Managing Large Repositories (Monorepos)
- **Monorepos:** Store multiple services/packages in one repository for shared configurations, dependencies, and unified tooling.
- **Sparse Checkout:** Acts as a **local folder filter** (not a branch)—downloads only the specific subdirectories you need on your machine without cloning the entire bulky monorepo.
- **Selective Builds:** Tools like **Turborepo**, **Nx**, or **Bazel** ensure CI pipelines only build and test the specific services affected by a commit instead of testing every service in the repo.
- **Git LFS (Large File Storage):** Stores heavy binary files (AI models, datasets, media) in external storage while keeping only lightweight text pointers inside Git.

### Rewriting Legacy History: `filter-branch` vs. `git filter-repo`
- **`git filter-branch` (Legacy):** Built-in history-rewriting command—officially **deprecated** because it is slow, error-prone, and easy to misuse.
- **`git filter-repo` (Modern Standard):** Fast, Python-based replacement recommended by Git for permanently purging leaked secrets, stripping accidentally committed large files, or extracting subdirectories into standalone repos.

### Submodules vs. Subtrees (Shared Code Across Repos)
When sharing common code (e.g., Terraform modules, shared libraries, proto schemas) across separate repositories without adopting a full monorepo:

| Aspect | Git Submodules | Git Subtrees |
| :--- | :--- | :--- |
| **How It Works** | Embeds an external repo as a **pointer (commit SHA)** inside a subdirectory (tracked via `.gitmodules`) | Copies the external repo's actual files and history directly into a subdirectory |
| **Repo Size & History** | Keeps parent repo lightweight; histories remain completely separate | Increases parent repo size; external history is merged into the parent repo |
| **Developer Experience** | Higher friction—requires `--recursive` clones, `git submodule update`, and managing detached `HEAD` states | Seamless—normal `git clone` and `git pull` work out of the box; contributors don't even need to know it's a subtree |
| **Pushing Upstream** | Push changes directly from inside the submodule folder | Supported via `git subtree push --prefix=<dir> <remote> <branch>` |
| **Best Used When** | You need strict version pinning to an independent external repo/dependency | You want low-friction shared code across microservice repos where teams frequently read and update it |

### Governance & GitOps
- **Governance at Scale:** Automate enforcement at every stage:
  1. **Commit:** Commit linting enforces message conventions.
  2. **Push:** Server-side hooks reject non-compliant code before it lands.
  3. **Pull Request:** Security bots automatically scan for secrets and vulnerabilities.
- **GitOps (Kubernetes & Argo CD / Flux):** Git becomes the single source of truth for infrastructure (**Desired State**).
  - A **cluster** is a group of servers (**nodes**) managed by **Kubernetes**.
  - **Self-Healing Clarification:** When an application instance crashes, Kubernetes does *not* provision a brand-new server—it schedules a replacement **container/pod** on an existing healthy **node** to match the Desired State stored in Git.
  - Tools like **Argo CD** or **Flux** continuously watch Git and automatically reconcile config commits into the cluster.

## Commands

- `git sparse-checkout init --cone && git sparse-checkout set <dir>` - Only check out specific folders from a monorepo
- `git lfs track "*.bin"` - Track heavy binary files via Git LFS pointers
- `git filter-repo --path <file> --invert-paths` - Permanently remove a sensitive or large file from Git history
- `git clone --recursive <repo-url>` - Clone a repository along with its Git submodules
- `git subtree push --prefix=<dir> <remote> <branch>` - Push subtree changes back to an upstream repo

## Examples

```bash
# Sparse checkout: pull only one service folder from a large monorepo
git clone --filter=blob:none --no-checkout <monorepo-url>
cd <repo>
git sparse-checkout init --cone
git sparse-checkout set services/notifications
git checkout main
```

## What I Learned

Git at organizational scale shifts from solo commands to workflow architecture—choosing between monorepos (with sparse checkout and selective builds) vs. multi-repo sharing (submodules vs. subtrees), enforcing automated governance hooks, and using GitOps so infrastructure stays declaratively synced to Git.
