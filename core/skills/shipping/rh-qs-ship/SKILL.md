---
name: rh-qs-ship
description: Create a pull request, generate a blog post draft, and update the backlog to ship a completed quickstart. Use after rh-qs-document produces the README.
---

# rh-qs-ship

## Purpose

Ship the completed quickstart: create a PR for review, draft a blog post for announcement, and update the backlog issue.

## When to use

- README and documentation are complete (from rh-qs-document)
- User asks to "create a PR", "ship it", "open a pull request"
- User asks to "write a blog post" for a completed quickstart

## Prerequisites

- `git` and `gh` CLI installed and authenticated
- Code is on a feature branch (or ready to be committed)
- Documentation is in place (README.md exists)

## Workflow

### 1. Assess state

```bash
git status
git branch -vv
git log --oneline -10
```

Determine:
- Are there uncommitted changes? → commit them
- Is the branch pushed to origin? → push if not
- What base branch to target? (usually `main`)

### 2. Create pull request

```bash
git push -u origin HEAD
gh pr create --base main --title "<title>" --body "$(cat <<'EOF'
## Summary

<2-3 bullets describing what this quickstart does>

## Components

- [ ] FastAPI backend (packages/api)
- [ ] React frontend (packages/ui)
- [ ] PostgreSQL + pgvector
- [ ] Helm chart with ai-architecture-charts dependencies
- [ ] GitHub Actions CI/CD

## Architecture

<paste Mermaid diagram or link to docs/images/architecture.png>

## Test plan

- [ ] `make lint` passes
- [ ] `make test` passes
- [ ] `make dev` starts all services
- [ ] `helm lint deploy/helm/<slug>/` passes
- [ ] Health endpoint responds
- [ ] Primary user flow works end-to-end

## How to review

1. Clone and run `make setup && make dev`
2. Open http://localhost:5173 (UI) and http://localhost:8000/docs (API)
3. Walk through the primary user flow described in README

EOF
)"
```

Print the PR URL for the user.

### 3. Generate blog post draft

Create a blog post announcing the quickstart. Save to `data/blog-drafts/<slug>-<date>.md`.

#### Blog template

```markdown
---
title: "Introducing <Quickstart Name>: <what it does> on Red Hat OpenShift AI"
date: <YYYY-MM-DD>
author: Red Hat AI Quickstarts Team
tags: [<industry>, <technology>, openshift-ai]
---

## What we built

<2-3 sentences: what the quickstart demonstrates and why it matters.>

## The problem

<What challenge does this address for enterprises? Why now?>

## How it works

<Brief architecture overview — what components, what AI capabilities.>

![Architecture](https://github.com/rh-ai-quickstart/<slug>/blob/main/docs/images/architecture.png)

## Key technologies

| Component | Role |
|-----------|------|
| Red Hat OpenShift AI | Platform for model serving and ML workflows |
| Llama Stack | Agent orchestration and RAG |
| vLLM | High-performance model inference |
| pgvector | Vector embeddings for semantic search |

## Try it yourself

The quickstart is available now in the [AI Quickstarts catalog](https://docs.redhat.com/en/learn/ai-quickstarts).

```bash
git clone https://github.com/rh-ai-quickstart/<slug>
cd <slug>
make setup && make dev
```

## What's next

<One sentence on potential extensions or related quickstarts.>

---

*This quickstart is part of the [Red Hat AI Quickstarts](https://docs.redhat.com/en/learn/ai-quickstarts) collection — production-ready reference implementations for AI/ML on OpenShift.*
```

#### Messaging guidelines

- Lead with business value, not technology
- Mention Red Hat OpenShift AI prominently
- Reference the catalog and repo
- Keep it under 500 words
- No marketing fluff — developers are the audience

### 4. Update backlog

If the quickstart originated from a GitHub issue:

```bash
gh issue comment <issue-number> \
  --repo rh-ai-quickstart/ai-quickstart-contrib \
  --body "Implementation PR: <pr-url>. Ready for review."
```

Optionally close the issue or add a label indicating completion.

### 5. Report to user

Present:
- PR URL
- Blog draft location
- Next steps (review, CI checks, merge)

## Modes

This skill can also operate in sub-modes:

| User says | Action |
|-----------|--------|
| "Create a PR" | Steps 1-2 only |
| "Write a blog post" | Step 3 only (from existing repo) |
| "Ship it" | Full workflow (steps 1-5) |

## What NOT to do

- Don't force-push to main/master
- Don't merge the PR (human review required)
- Don't commit secrets or .env files
- Don't publish the blog (it's a draft for review)
- Don't close issues without user confirmation

## Output

- PR URL (printed to user)
- `data/blog-drafts/<slug>-<YYYY-MM-DD>.md`
