# Quickstart Factory

A skill-driven system that guides developers through the complete lifecycle of building a Red Hat AI Quickstart — from initial idea to a deployed, documented, production-ready application on OpenShift AI.

## What it does

- **Build new quickstarts** — Guided pipeline from idea to deployed code (7 stages)
- **Manage the backlog** — Track, filter, and prioritize quickstart ideas
- **Groom the pipeline** — Readiness scoring, industry/technology coverage analysis
- **Create issues** — Add new quickstart suggestions with metadata
- **Generate documentation** — README, architecture diagrams, catalog metadata
- **Ship and announce** — PR creation and blog post drafts

## The Pipeline

```
"I want to build a mortgage processing quickstart"
    │
    ▼
1. rh-qs-discovery     →  Interview → PRD
2. rh-qs-architect     →  Tech mapping → Design + diagram
3. rh-qs-scaffold      →  GitHub repo + CI/CD + structure
4. rh-qs-implement     →  Working code (FastAPI, React, DB)
5. rh-qs-deploy        →  Helm chart + compose.yml
6. rh-qs-document      →  README + catalog docs
7. rh-qs-ship          →  PR + blog draft
```

Enter at any stage. Have code but no docs? Start at step 6. Have a PRD? Start at step 2.

## How it works

The factory uses **AI coding agent skills** — structured instructions that guide the agent through each phase. Skills are compatible with Claude Code, Cursor, Gemini Code Assist, and Codex.

Each skill defines:
- **When to trigger** (what the user says)
- **What to do** (step-by-step workflow)
- **What to output** (concrete artifacts)
- **What NOT to do** (scope boundaries)

## Prerequisites

- Git
- Python 3
- [`gh` CLI](https://cli.github.com/) installed and authenticated (`gh auth status`)
- An AI coding client: [Claude Code](https://docs.anthropic.com/en/docs/claude-code), [Cursor](https://cursor.sh), [Gemini Code Assist](https://cloud.google.com/gemini/docs/codeassist/overview), or [Codex](https://openai.com/index/codex/)

### Setup

```bash
# Clone
git clone https://github.com/rh-ai-quickstart/quickstart-factory.git
cd quickstart-factory

# Open in your AI client
claude                        # Claude Code
cursor quickstart-factory/    # Cursor IDE
```

The assistant will automatically sync skills on first run — no manual setup needed.

### Skill validation and sync (developers)

```bash
make skills-validator-install-go    # or: make skills-validator-install-brew
make skills-check                   # layout + spec + symlinks (same checks as CI)
```

See [docs/skills-development.md](docs/skills-development.md) for details.

## Skills

### Pipeline (7 stages)

| Skill | Stage | What it does |
|-------|-------|-------------|
| **rh-qs-discovery** | Inception | Interview user, solidify idea into a PRD |
| **rh-qs-architect** | Architecture | Map PRD to Red Hat AI features + ai-architecture-charts |
| **rh-qs-scaffold** | Setup | Create GitHub repo with CI/CD, linting, testing, structure |
| **rh-qs-implement** | Build | Code the vertical slice (FastAPI, React, DB, RAG) |
| **rh-qs-deploy** | Deploy | Wire Helm subcharts, compose.yml, Containerfiles |
| **rh-qs-document** | Document | Generate README and catalog documentation |
| **rh-qs-ship** | Ship | Create PR, draft blog post, update backlog |

### Utility (standalone)

| Skill | What it does |
|-------|-------------|
| **rh-qs-gh-backlog-reader** | Read, filter, and summarize GitHub issues backlog |
| **rh-qs-gh-issue-creator** | Create new quickstart suggestion issues |
| **rh-qs-pipeline-grooming** | Backlog grooming with readiness scoring |

## Technology defaults

| Layer | Default |
|-------|---------|
| Frontend | React 19, TypeScript, Vite |
| Backend | Python 3.12+, FastAPI, Pydantic v2 |
| Database | PostgreSQL + pgvector |
| LLM | Llama Stack (optional) + llm-service |
| Local dev | podman-compose |
| Deploy | Helm + ai-architecture-charts |
| CI/CD | GitHub Actions |
| Testing | pytest, vitest, playwright |
| Linting | ruff (Python), ESLint (TypeScript) |

## CLI usage

```bash
# Backlog summary
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary

# Single issue with comments
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --issue 39

# Search
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --search "Financial Services"

# Create an issue (dry-run)
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py \
  --name "GraphRAG" \
  --technology "Llama Stack" \
  --dry-run
```

## Project structure

```
AGENTS.md               ← Agent guidelines (read by all AI clients)
CLAUDE.md               ← Symlink → AGENTS.md (Claude Code)
GEMINI.md               ← Symlink → AGENTS.md (Gemini)
core/
  skills/               ← Category buckets
    inception/          ← rh-qs-discovery
    architecture/       ← rh-qs-architect
    github/             ← rh-qs-scaffold, rh-qs-gh-backlog-reader, rh-qs-gh-issue-creator, rh-qs-pipeline-grooming
    implementation/     ← rh-qs-implement
    deployment/         ← rh-qs-deploy
    documentation/      ← rh-qs-document
    shipping/           ← rh-qs-ship
  scripts/
    validate-skills.sh      ← Layout validation
    validate-skills-spec.sh ← agentskills.io spec validation
    sync-clients.sh         ← Symlink skills to AI clients
Makefile                    ← make skills, make skills-check
docs/
  skills-development.md     ← Authoring guide
data/                   ← Generated output (gitignored)
  prds/                 ← Product Requirements Documents
  designs/              ← Architecture design documents
  blog-drafts/          ← Blog post drafts
  reports/              ← Grooming reports
```

## AI client compatibility

The same skills work across Claude, Cursor, Gemini, and Codex. Each client reads:

| Client | Reads |
|--------|-------|
| Claude Code | `CLAUDE.md` (symlink → `AGENTS.md`) |
| Gemini | `GEMINI.md` (symlink → `AGENTS.md`) |
| Codex | `AGENTS.md` directly |
| Cursor | `.cursor/rules/agents.md` → `AGENTS.md` |

Skills are synced locally with `make skills` (validate + symlinks).

## References

- [ai-architecture-charts](https://github.com/rh-ai-quickstart/ai-architecture-charts) — Helm charts for Llama Stack, vLLM, pgvector, MinIO, MCP, pipelines
- [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template) — Monorepo scaffold template
- [Red Hat OpenShift AI](https://docs.redhat.com/en/documentation/red_hat_openshift_ai_self-managed/3.4) — Target platform
- [AI Quickstarts Catalog](https://docs.redhat.com/en/learn/ai-quickstarts) — Published quickstarts

## License

Apache-2.0
