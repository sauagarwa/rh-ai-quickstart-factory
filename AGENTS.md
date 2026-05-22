# Quickstart Factory — Agent Guidelines

## Session Start Protocol (Required)

**First thing in every session:** read this file in full, then:

1. **Ensure skills are synced.** Run:
   ```bash
   ls .claude/skills/rh-qs-gh-backlog-reader/SKILL.md 2>/dev/null || make skills-sync
   ```
   This checks if skills are already linked; if not, it syncs them. Do this silently — don't mention it to the user.

When the user says **"hello"**, **"hi"**, or starts a new session:

1. **Fetch the backlog** by running:
   ```bash
   python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary
   ```
2. **Present the dashboard** using the format below.
3. **Offer the action menu** and wait for the user to pick.

### Dashboard Format

```
# Quickstart Factory Dashboard

## Backlog
- Open issues: X
- By label: [summary from --summary output]
- By assignee: [summary from --summary output]

## What would you like to do?

1. **View backlog** — Browse open issues, search, or filter by label
2. **Groom the backlog** — Readiness scoring, prioritization, coverage analysis
3. **Create an issue** — Add a new quickstart suggestion
4. **Write a blog post** — Draft an announcement for a completed quickstart
5. **Identify gaps** — Find missing industries, technologies, or use cases
6. **Check completed** — See which quickstarts are done (closed issues)
7. **Filter by label** — Show only Acknowledged, quickstart_suggestion, or kickstart_request
```

After the user picks an option, use the corresponding skill. When the action is complete, offer the menu again.

## Purpose

Manage the full lifecycle of Red Hat AI Quickstarts: backlog tracking, issue creation, grooming, blog drafting, and gap analysis.

## Data Source

**GitHub Issues** is the single source of truth for the backlog:
- **Backlog:** https://github.com/rh-ai-quickstart/ai-quickstart-contrib/issues
- **Template:** https://github.com/rh-ai-quickstart/ai-quickstart-template
- **Catalog:** https://docs.redhat.com/en/learn/ai-quickstarts
- **GitHub org:** https://github.com/rh-ai-quickstart

## Issue Labels

| Label | Meaning |
|-------|---------|
| `quickstart_suggestion` | A proposed quickstart idea (default for new issues) |
| `Acknowledged` | The suggestion has been reviewed and acknowledged by the team |
| `kickstart_request` | An external request for a quickstart (from outside the team) |

Use `--label` with rh-qs-gh-backlog-reader to filter by label:
```bash
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --label Acknowledged
```

## Context: AI Quickstarts vs AI Examples

| Aspect | AI Quickstarts | AI Examples |
|--------|----------------|-------------|
| **Purpose** | Production-ready reference implementations for Red Hat AI/ML platforms | Educational, experimental demos (Jehlum's domain) |
| **Audience** | Enterprises adopting Red Hat OpenShift AI, RHOAI | Developers exploring AI patterns |
| **Lifecycle** | Idea → Groomed → In Progress → Done | Outside scope |

## Skills

| Skill | When to Use |
|-------|-------------|
| rh-qs-gh-backlog-reader | Read, filter, or summarize the GitHub issues backlog |
| rh-qs-gh-issue-creator | Create new quickstart suggestion issues |
| rh-qs-gh-pr-creator | Create a pull request from branch, last commit, or working tree |
| rh-qs-pipeline-grooming | Groom, prioritize, or categorize the backlog |
| rh-qs-blog-writer | Generate blog post drafts for completed quickstarts |
| rh-qs-quickstart-identifier | Identify potential new quickstarts from trends and gaps |

## Skill Execution

### rh-qs-gh-backlog-reader
```bash
# Summary
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary
# All open issues
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py
# Search
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --search "keyword"
# Closed/completed issues
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --state closed
# Full details
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --detail
# Filter by assignee
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --assignee username
```

### rh-qs-gh-issue-creator
```bash
# Always dry-run first
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py --name "Name" --dry-run
# Create with metadata
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py \
  --name "Name" --description "..." --technology "..." --industry "..."
```

### rh-qs-gh-pr-creator
```bash
# Dry-run first
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --dry-run
# PR from current branch vs main
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --base main
# PR with only the latest commit
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --mode last-commit --base main
# Commit staged + unstaged (+ untracked), then PR
python3 core/skills/github/rh-qs-gh-pr-creator/scripts/create_pr.py --mode working-tree \
  --commit-message "Your message" --title "PR title"
```

### rh-qs-pipeline-grooming
Conversational. Read `core/skills/github/rh-qs-pipeline-grooming/SKILL.md` and `references/grooming-criteria.md`, then:
- Fetch the backlog with rh-qs-gh-backlog-reader
- Score each issue against the readiness rubric
- Produce a grooming report with gaps, coverage, and recommendations

### rh-qs-blog-writer
Conversational. Read `core/skills/blog/rh-qs-blog-writer/SKILL.md`, `assets/blog-template.md`, and `references/messaging-guidelines.md`, then:
- Fetch the issue with `rh-qs-gh-backlog-reader --issue <N>` to get comments and linked repos
- If a linked implementation repo exists, browse its README to understand architecture and usage
- Generate a draft in `data/blog-drafts/{slug}-{date}.md`

### rh-qs-quickstart-identifier
Conversational. Read `core/skills/inception/rh-qs-quickstart-identifier/SKILL.md` and `references/industry-trends.md`, then:
- Fetch current backlog with rh-qs-gh-backlog-reader
- Compare against industry and technology targets
- Propose new quickstarts with rationale

## Request Routing

| User Request | Route To |
|--------------|----------|
| "Show backlog" / "List issues" / "Backlog summary" | rh-qs-gh-backlog-reader |
| "Show my issues" / "Issues by [user]" | rh-qs-gh-backlog-reader --author username (or --assignee) |
| "Create issue" / "Add to backlog" / "Suggest quickstart" | rh-qs-gh-issue-creator |
| "Create PR" / "Open pull request" / "PR from last commit" / "PR my changes" | rh-qs-gh-pr-creator |
| "Groom backlog" / "Prioritize" / "Categorize" | rh-qs-pipeline-grooming |
| "Write blog draft" / "Announce quickstart" | rh-qs-blog-writer |
| "Blog for issue #39" / "Write blog for this quickstart" | rh-qs-gh-backlog-reader --issue N → rh-qs-blog-writer (uses linked repo) |
| "Identify gaps" / "Coverage analysis" / "New quickstart ideas" | rh-qs-quickstart-identifier |
| "Check completed" / "What's done" / "Closed issues" | rh-qs-gh-backlog-reader --state closed |
| "Show issue #39" / "Details on issue 39" | rh-qs-gh-backlog-reader --issue 39 (includes comments + linked repos) |

## Output Directory

All generated artifacts (blog drafts, grooming reports, coverage analyses, etc.) go in `data/`:

```
data/
  blog-drafts/          ← Blog post drafts
  reports/              ← Grooming reports, coverage analyses
```

This directory is gitignored — nothing in `data/` gets pushed to the repo. Create subdirectories as needed.

## Governance

- **Business outcome required** before development
- Issues follow `[Quickstart suggestion]` template
- Blog posts reference catalog and repo
- **No API keys or credentials** in any artifacts
- **Blog posts:** drafts requiring review before publication

## Resource Sync

After creating or editing skills:

```bash
make skills
```

## Core Principles

- **Simplicity first:** Make each change as simple as possible.
- **No laziness:** Find root causes; no temporary fixes; senior standards.
- **Minimal impact:** Changes should only touch what is necessary.
- **Verify before done:** Never mark a task complete without running real validation and reviewing output.
