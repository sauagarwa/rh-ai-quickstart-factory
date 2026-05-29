---
name: rh-qs-gh-issue-creator
description: Create new quickstart suggestion issues in the rh-ai-quickstart/ai-quickstart-contrib backlog. Use when adding new ideas to the backlog.
---

# rh-qs-gh-issue-creator

## Purpose

Create `[Quickstart suggestion]` issues in the GitHub backlog with proper metadata and duplicate detection.

## When to use

- User wants to add a new quickstart idea to the backlog
- User says "create issue", "add to backlog", or "suggest quickstart"
- After rh-qs-discovery produces a PRD (capture it as a backlog issue)

## Requirements

- `gh` CLI installed and authenticated
- Python 3

## Usage

```bash
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py [options]
```

### Flags

| Flag | Description |
|------|-------------|
| `--name` | Quickstart name (required) |
| `--description` | Description of the quickstart |
| `--technology` | Key technologies (comma-separated) |
| `--industry` | Target industry |
| `--dry-run` | Preview without creating |

### Examples

```bash
# Always dry-run first
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py \
  --name "Mortgage Application Processing" \
  --description "AI-assisted mortgage document processing with RAG" \
  --technology "Llama Stack, pgvector, FastAPI" \
  --industry "Financial Services" \
  --dry-run

# Create for real
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py \
  --name "Mortgage Application Processing" \
  --description "AI-assisted mortgage document processing with RAG" \
  --technology "Llama Stack, pgvector, FastAPI" \
  --industry "Financial Services"
```

## Safety

- Always run with `--dry-run` first and show the user what will be created
- Script checks for duplicate titles before creating
- Never create issues without user confirmation
