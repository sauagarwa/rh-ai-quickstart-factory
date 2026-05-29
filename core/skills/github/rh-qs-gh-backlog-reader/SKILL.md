---
name: rh-qs-gh-backlog-reader
description: Read, filter, and summarize the AI Quickstart backlog from GitHub issues. Use when viewing the backlog, searching issues, checking details, or generating summaries.
---

# rh-qs-gh-backlog-reader

## Purpose

Read and display AI Quickstart backlog from GitHub issues in `rh-ai-quickstart/ai-quickstart-contrib`.

## When to use

- User asks to see the backlog, list issues, or check status
- Need issue details (comments, linked repos) for another skill
- Filtering by label, author, assignee, or search term

## Requirements

- `gh` CLI installed and authenticated (`gh auth status`)
- Python 3

## Usage

```bash
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py [options]
```

### Flags

| Flag | Description |
|------|-------------|
| `--summary` | Show backlog summary (counts by label, assignee) |
| `--issue N` | Show single issue with comments and linked repos |
| `--search "keyword"` | Search issue titles and bodies |
| `--label NAME` | Filter by label (Acknowledged, quickstart_suggestion, kickstart_request) |
| `--author USER` | Filter by issue author |
| `--assignee USER` | Filter by assignee |
| `--state STATE` | open (default) or closed |
| `--detail` | Show full details for all issues |

### Examples

```bash
# Backlog summary
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary

# Single issue with comments
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --issue 39

# Search
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --search "Financial Services"

# Completed quickstarts
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --state closed

# Filter by label
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --label Acknowledged
```

## Labels

| Label | Meaning |
|-------|---------|
| `quickstart_suggestion` | A proposed quickstart idea |
| `Acknowledged` | Reviewed and accepted by the team |
| `kickstart_request` | External request for a quickstart |
