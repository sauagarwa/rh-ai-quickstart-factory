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

1. **Build a new quickstart** — Start from an idea, guided through the full pipeline
2. **View backlog** — Browse open issues, search, or filter by label
3. **Groom the backlog** — Readiness scoring, prioritization, coverage analysis
4. **Create an issue** — Add a new quickstart suggestion
5. **Check completed** — See which quickstarts are done (closed issues)
6. **Filter by label** — Show Acknowledged, quickstart_suggestion, or kickstart_request
```

After the user picks an option, use the corresponding skill. When the action is complete, offer the menu again.

## Purpose

Manage the full lifecycle of Red Hat AI Quickstarts: from idea inception through implementation, deployment, documentation, and shipping.

## Data Source

**GitHub Issues** is the single source of truth for the backlog:
- **Backlog:** https://github.com/rh-ai-quickstart/ai-quickstart-contrib/issues
- **Template:** https://github.com/rh-ai-quickstart/ai-quickstart-template
- **Catalog:** https://docs.redhat.com/en/learn/ai-quickstarts
- **GitHub org:** https://github.com/rh-ai-quickstart
- **Helm charts:** https://github.com/rh-ai-quickstart/ai-architecture-charts

## The Pipeline

The factory operates as a **7-stage pipeline**. Each skill takes input from the previous stage and produces output for the next.

```
1. rh-qs-discovery    →  PRD (idea → structured requirements)
2. rh-qs-architect    →  Design doc (PRD → tech mapping + architecture)
3. rh-qs-scaffold     →  GitHub repo (design → CI/CD + structure)
4. rh-qs-implement    →  Working code (scaffold → vertical slice)
5. rh-qs-deploy       →  Helm + compose (code → deployment configs)
6. rh-qs-document     →  README + docs (implementation → documentation)
7. rh-qs-ship         →  PR + blog (docs → published)
```

Users can enter at any stage. If they already have a PRD, start at step 2. If they have code, start at step 5 or 6.

## Skills

### Pipeline Skills (7)

| Skill | Stage | What it does |
|-------|-------|-------------|
| rh-qs-discovery | 1. Inception | Interview user → produce PRD |
| rh-qs-architect | 2. Architecture | Map PRD → Red Hat AI features + ai-architecture-charts + diagram |
| rh-qs-scaffold | 3. Setup | Create GitHub repo with CI/CD, linting, testing, directory structure |
| rh-qs-implement | 4. Build | Code the vertical slice (FastAPI, React, DB, RAG) |
| rh-qs-deploy | 5. Deploy | Wire Helm subcharts, compose.yml, Containerfiles |
| rh-qs-document | 6. Document | Generate README and catalog documentation |
| rh-qs-ship | 7. Ship | Create PR, draft blog post, update backlog |

### Utility Skills (3)

| Skill | What it does |
|-------|-------------|
| rh-qs-gh-backlog-reader | Read, filter, and summarize GitHub issues backlog |
| rh-qs-gh-issue-creator | Create new quickstart suggestion issues |
| rh-qs-pipeline-grooming | Groom, prioritize, and categorize the backlog |

## Skill Execution

### rh-qs-discovery
Conversational. Read `core/skills/inception/rh-qs-discovery/SKILL.md`, then:
- Interview the user about their quickstart idea
- Accept uploaded documents as context
- Produce PRD at `data/prds/<slug>.md`

### rh-qs-architect
Conversational. Read `core/skills/architecture/rh-qs-architect/SKILL.md`, then:
- Map PRD to ai-architecture-charts (llama-stack, llm-service, pgvector, minio, mcp-servers, ingestion-pipeline)
- Map to Red Hat OpenShift AI features
- Present component bill of materials for user approval
- Generate Mermaid architecture diagram

### rh-qs-scaffold
Read `core/skills/github/rh-qs-scaffold/SKILL.md`, then:
- Create GitHub repository with `gh repo create`
- Set up GitHub Actions (ci.yaml, integration.yaml, deploy.yaml)
- Configure branch protection, linting (ruff, eslint), testing (pytest, vitest, playwright)
- Create directory structure and Makefile

### rh-qs-implement
Read `core/skills/implementation/rh-qs-implement/SKILL.md`, then:
- Build FastAPI backend, React frontend, DB schema, RAG pipeline as needed
- Follow design document for component selection
- Run `make lint && make test` before done

### rh-qs-deploy
Read `core/skills/deployment/rh-qs-deploy/SKILL.md`, then:
- Add ai-architecture-charts as Helm subchart dependencies
- Configure values.yaml (model selection, services)
- Set up compose.yml for local dev
- Create Containerfiles
- Verify with `helm lint`

### rh-qs-document
Read `core/skills/documentation/rh-qs-document/SKILL.md`, then:
- Generate README.md from implementation
- Include architecture diagram, requirements, deploy steps
- Validate all documented commands actually exist

### rh-qs-ship
Read `core/skills/shipping/rh-qs-ship/SKILL.md`, then:
- Create PR with structured summary
- Generate blog post draft at `data/blog-drafts/<slug>-<date>.md`
- Update backlog issue

### rh-qs-gh-backlog-reader
```bash
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --issue 39
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --search "keyword"
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --state closed
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --label Acknowledged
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

### rh-qs-pipeline-grooming
Conversational. Read `core/skills/github/rh-qs-pipeline-grooming/SKILL.md` and `references/grooming-criteria.md`, then:
- Fetch the backlog with rh-qs-gh-backlog-reader
- Score each issue against the readiness rubric
- Produce a grooming report at `data/reports/grooming-<date>.md`

## Request Routing

| User Request | Route To |
|--------------|----------|
| "Hello" / "Hi" / new session | Dashboard → menu |
| "I want to build X" / "New quickstart" / "I have an idea" | rh-qs-discovery |
| "Plan the architecture" / "What components do I need?" | rh-qs-architect |
| "Create the repo" / "Set up the project" / "Configure CI" | rh-qs-scaffold |
| "Build it" / "Implement" / "Write the code" | rh-qs-implement |
| "Set up deployment" / "Wire Helm" / "Add Llama Stack" | rh-qs-deploy |
| "Write the README" / "Generate docs" | rh-qs-document |
| "Ship it" / "Create PR" / "Write blog post" | rh-qs-ship |
| "Show backlog" / "List issues" / "Backlog summary" | rh-qs-gh-backlog-reader |
| "Create issue" / "Add to backlog" / "Suggest quickstart" | rh-qs-gh-issue-creator |
| "Groom backlog" / "Prioritize" / "Coverage analysis" | rh-qs-pipeline-grooming |
| "Show issue #39" / "Details on issue 39" | rh-qs-gh-backlog-reader --issue 39 |
| "Check completed" / "What's done" | rh-qs-gh-backlog-reader --state closed |

## Issue Labels

| Label | Meaning |
|-------|---------|
| `quickstart_suggestion` | A proposed quickstart idea (default for new issues) |
| `Acknowledged` | The suggestion has been reviewed and acknowledged by the team |
| `kickstart_request` | An external request for a quickstart (from outside the team) |

## Technology Defaults

| Layer | Default |
|-------|---------|
| Frontend | React 19, TypeScript, Vite, TanStack Router/Query |
| Backend | Python 3.12+, FastAPI, Pydantic v2 |
| Database | PostgreSQL (SQLAlchemy 2 async + Alembic) |
| Vector DB | pgvector (PostgreSQL extension) |
| LLM Orchestration | Llama Stack (optional) |
| Model Serving | vLLM via llm-service chart |
| Monorepo | Turborepo, pnpm (Node), uv (Python) |
| Local Runtime | compose.yml + podman-compose |
| Linting | ruff (Python), ESLint + Prettier (TypeScript) |
| Testing | pytest, vitest, playwright |
| CI/CD | GitHub Actions |
| Deploy Platform | Red Hat OpenShift AI 3.4 |
| Helm Charts | ai-architecture-charts |

## Output Directory

All generated artifacts go in `data/`:

```
data/
  prds/            ← Product Requirements Documents
  designs/         ← Architecture design documents
  blog-drafts/     ← Blog post drafts
  reports/         ← Grooming reports, coverage analyses
```

This directory is gitignored — nothing in `data/` gets pushed to the repo.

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
