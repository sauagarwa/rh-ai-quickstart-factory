# Quickstart Factory

An AI-powered tool for managing the full lifecycle of [Red Hat AI Quickstarts](https://docs.redhat.com/en/learn/ai-quickstarts) — from idea to published quickstart. Just say **"hello"** and your AI assistant takes it from there.

## What it does

Quickstart Factory connects your AI coding assistant (Claude, Cursor, Gemini, or Codex) to the [AI Quickstart backlog](https://github.com/rh-ai-quickstart/ai-quickstart-contrib/issues) on GitHub, giving you a conversational interface to:

- **Browse and search** the backlog — filter by author, assignee, label, or keyword
- **Create issues** — add new quickstart suggestions with metadata
- **Groom the backlog** — readiness scoring, prioritization, coverage analysis
- **Write blog posts** — generate drafts for completed quickstarts
- **Identify gaps** — find missing industries, technologies, or use cases
- **Create quickstart READMEs** — generate or replace a quickstart repo’s README from the implementation (catalog structure, deploy-focused)

## How it works

Open the project in your AI client and say **"hello"**. The assistant automatically syncs skills, fetches the live backlog from GitHub, and presents a dashboard:

![Dashboard](screenshots/06-dashboard.png)

From there, just ask what you need in natural language — query issues, drill into details, discover linked implementation repos, and generate blog drafts:

![Blog draft](screenshots/12-blog-draft-preview.png)

See the [full walkthrough with screenshots](screenshots/README.md) for the complete workflow.

## Getting started

### Prerequisites

- Python 3
- [`gh` CLI](https://cli.github.com/) installed and authenticated (`gh auth status`)
- An AI coding client: [Claude Code](https://docs.anthropic.com/en/docs/claude-code), [Cursor](https://cursor.sh), [Gemini Code Assist](https://cloud.google.com/gemini/docs/codeassist/overview), or [Codex](https://openai.com/index/codex/)
- **Optional (skill authors / CI parity):** [skill-validator](https://github.com/agent-ecosystem/skill-validator) for agentskills.io checks — install with `make skills-validator-install-go` or `make skills-validator-install-brew` ([guide](docs/skills-development.md))

### Setup

1. Clone the repository:

```bash
git clone https://github.com/ccamacho/quickstart-factory.git
cd quickstart-factory
```

2. Open in your AI client and say **"hello"**:

```bash
claude                       # Claude Code
cursor quickstart-factory/   # Cursor IDE
```

The assistant will automatically sync skills on first run — no manual setup needed.

### Skill validation and sync (developers)

```bash
make skills-validator-install-go    # or: make skills-validator-install-brew
make skills-check                   # layout + spec + symlinks (same checks as CI)
```

See [docs/skills-development.md](docs/skills-development.md) for install options, validation targets, and authoring new skills.

**Skill namespacing:** every factory skill id starts with **`rh-qs-`** (for example `rh-qs-gh-backlog-reader`) so they do not collide with other Agent Skills in your editor. Details in [core/skills/README.md](core/skills/README.md#skill-namespacing-rh-qs-).

## Skills

| Skill | What it does |
|-------|-------------|
| **rh-qs-gh-backlog-reader** | Read, filter, and summarize GitHub issues. Supports `--issue` (single issue with comments and linked repos), `--author`, `--assignee`, `--label`, `--search`, `--state`, `--detail`. |
| **rh-qs-gh-issue-creator** | Create new `[Quickstart suggestion]` issues with duplicate detection. Supports `--name`, `--description`, `--technology`, `--industry`, `--dry-run`. |
| **rh-qs-gh-pr-creator** | Open a GitHub PR from the current repo: all branch commits, last commit only, or after committing staged/unstaged changes. |
| **rh-qs-pipeline-grooming** | AI-assisted backlog grooming with readiness scoring, industry/technology coverage analysis, and prioritization recommendations. |
| **rh-qs-blog-writer** | Generate blog post drafts for completed quickstarts using standard templates and messaging guidelines. |
| **rh-qs-quickstart-identifier** | Gap analysis comparing the current backlog against industry trends and technology adoption targets. |
| **rh-qs-quickstart-create-readme** | Read the implementation and create or replace `README.md` using the standard quickstart structure (requirements, deploy, architecture). |

## CLI usage

You can also run the scripts directly:

```bash
# Backlog summary
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --summary

# Single issue with comments and linked repos
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --issue 39

# Issues by a specific author
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --author ccamacho

# Search for topics
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --search "Financial Services"

# Filter by label
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --label Acknowledged

# Create an issue (dry-run first)
python3 core/skills/github/rh-qs-gh-issue-creator/scripts/create_issues.py \
  --name "GraphRAG" \
  --technology "Llama Stack" \
  --dry-run
```

## Resources

- **Backlog:** https://github.com/rh-ai-quickstart/ai-quickstart-contrib/issues
- **Quickstart template:** https://github.com/rh-ai-quickstart/ai-quickstart-template
- **Quickstart catalog:** https://docs.redhat.com/en/learn/ai-quickstarts
- **GitHub org:** https://github.com/rh-ai-quickstart

## Project structure

```
AGENTS.md               ← AI agent guidelines (read by all clients)
CLAUDE.md               ← Symlink → AGENTS.md (for Claude Code)
GEMINI.md               ← Symlink → AGENTS.md (for Gemini)
core/
  skills/               ← Category buckets (see core/skills/README.md)
    github/             ← rh-qs-gh-backlog-reader, rh-qs-gh-issue-creator, rh-qs-gh-pr-creator, rh-qs-pipeline-grooming
    blog/               ← rh-qs-blog-writer
    inception/          ← rh-qs-quickstart-identifier, rh-qs-idea-inception
    implementation/     ← rh-qs-quickstart-create-from-template, …
    deployment/         ← rh-qs-helm-add-minio, rh-qs-helm-add-llamastack, …
    documentation/      ← rh-qs-quickstart-create-readme, rh-qs-quickstart-update-readme
    openshift-ai/       ← rh-qs-openshift-ai-integration, rh-qs-rag-architecture, …
    orchestration/      ← rh-qs-orchestrator
  scripts/
    validate-skills.sh      ← Layout / minimal frontmatter
    validate-skills-spec.sh ← agentskills.io (skill-validator)
    sync-clients.sh         ← Symlink skills to AI clients
Makefile                    ← make skills, make skills-check, make skills-validator-install-*
docs/
  skills-development.md     ← skill-validator install, validate, sync, CI
data/                   ← Generated output (gitignored)
  blog-drafts/          ← Blog post drafts
  reports/              ← Grooming reports
```

## Multi-client support

The same skills work across Claude, Cursor, Gemini, and Codex. Each client reads `AGENTS.md` through its preferred file:

| Client | Reads from |
|--------|-----------|
| Claude Code | `CLAUDE.md` → `AGENTS.md` |
| Gemini | `GEMINI.md` → `AGENTS.md` |
| Codex | `AGENTS.md` directly |
| Cursor | `.cursor/rules/agents.md` → `AGENTS.md` |

Skills are synced locally with `make skills` (layout + [skill-validator](https://github.com/agent-ecosystem/skill-validator) spec check + symlinks). On merge to **`main`** or **`dev`**, the [Sync Skills workflow](.github/workflows/sync-skills.yaml) runs the same validators and can auto-update `core/skills/marketplace/` from `rhdp-skills-marketplace`.

## License

Licensed under Apache License 2.0. See [`LICENSE`](./LICENSE).
