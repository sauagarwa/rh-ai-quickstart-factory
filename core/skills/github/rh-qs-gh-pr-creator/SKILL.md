---
name: rh-qs-gh-pr-creator
description: Create a GitHub pull request from the current repo using gh CLI. Use for PR from last commit only, all branch commits, or after committing staged and unstaged changes.
---

# rh-qs-gh-pr-creator

## Purpose

Open a pull request on the **current git repository** using the [`gh` CLI](https://cli.github.com/). Supports three scopes of changes:

| Mode | When to use |
|------|-------------|
| `branch` (default) | Current branch already has commits to merge into `main` / `dev` |
| `last-commit` | Only the **latest commit** should be in the PR (cherry-picks onto a temp branch if multiple commits are ahead of base) |
| `working-tree` | **Staged + unstaged** changes not committed yet — commits them first, then opens the PR |

Works on any repo with `origin` and a GitHub remote (including `quickstart-factory` and quickstart implementation repos).

## Requirements

- `git` and `gh` installed; `gh auth status` succeeds
- On a feature branch (not base branch) for `branch` / `last-commit` modes, unless using `working-tree`
- User has push access to `origin`

## Safety

- **Never** `git push --force` to `main` or `master`; `last-commit` mode uses `--force-with-lease` only on temporary `pr/last-commit-*` branches
- **Never** commit `.env`, `*.pem`, `*.key`, or `data/` — check `git status` before `working-tree` mode
- Ask for PR title/body if the user cares about messaging; use `--dry-run` first when unsure
- Only commit when the user wants a PR from working tree (explicit request or `working-tree` mode)

## Usage

```bash
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py [options]
```

### Flags

| Flag | Description |
|------|-------------|
| `--mode branch` | PR includes all commits on current branch vs `--base` (default) |
| `--mode last-commit` | PR includes only `HEAD` commit vs base |
| `--mode working-tree` | `git add` staged + unstaged (and untracked unless `--no-untracked`), commit, push, PR |
| `--base` | Base branch (default: `main`, else `master`, else `dev`) |
| `--title` | PR title (default: latest commit subject or branch name) |
| `--body` | PR body markdown |
| `--body-file` | PR body from file |
| `--commit-message` | Commit message for `working-tree` mode |
| `--draft` | Create draft PR |
| `--remote` | Remote name (default: `origin`) |
| `--no-untracked` | `working-tree`: only stage tracked file changes |
| `--dry-run` | Show planned git/gh steps without committing or creating PR |

### Examples

```bash
# Preview PR from current branch (all commits ahead of main)
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --dry-run

# PR for everything on this branch vs main
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --base main

# PR containing only the last commit
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --mode last-commit --base dev

# Commit all local changes (staged + unstaged + untracked) then open PR
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py \
  --mode working-tree \
  --commit-message "Add rh-qs-gh-pr-creator skill" \
  --title "Add GitHub PR creation skill" \
  --base main

# Staged + unstaged tracked files only (skip untracked)
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py \
  --mode working-tree \
  --no-untracked \
  --commit-message "Update skills README"
```

## Agent workflow

1. Run `git status`, `git branch -vv`, and `git log --oneline -5` to see state.
2. Confirm target **base** branch (`main` or `dev`) with the user if ambiguous.
3. Choose mode:
   - Uncommitted work → `working-tree`
   - Single commit to land → `last-commit`
   - Feature branch with multiple commits → `branch`
4. Run with `--dry-run`, show the user summary + diff stat, then run without `--dry-run`.
5. Return the PR URL from `gh pr create` output.

For full commit history context on the PR, you can still run `git log main...HEAD` and `git diff main...HEAD` before step 4 to draft the body.

## Manual equivalent (no script)

```bash
git status
git push -u origin HEAD
gh pr create --base main --title "Your title" --body "$(cat <<'EOF'
## Summary
- ...

## Test plan
- [ ] ...
EOF
)"
```
