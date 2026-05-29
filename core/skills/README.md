# Quickstart Factory Skills

Skills are organized as `core/skills/<category>/<skill-name>/SKILL.md`.

## Skill namespacing (`rh-qs-`)

Every Quickstart Factory skill uses the **`rh-qs-`** prefix (**R**ed **H**at **Q**uick**s**tart) so factory skills stay distinct from other Agent Skills in the same session.

| Concept | Example |
|---------|---------|
| **Prefix** | `rh-qs-` |
| **Category folder** | `github/`, `deployment/`, `architecture/` (not prefixed) |
| **Skill directory + `name:`** | `rh-qs-scaffold` |
| **On disk** | `core/skills/github/rh-qs-scaffold/SKILL.md` |
| **After `make skills-sync`** | `.cursor/skills/rh-qs-scaffold` → symlink |

**Rules:**
- The YAML `name:` in frontmatter **must match** the skill directory name exactly.
- Use **hyphens only** in `name` (no underscores).
- Refer to skills by full prefixed name (e.g. `rh-qs-deploy`, not `deploy`).

## Pipeline Skills (7)

| # | Category | Skill | Purpose |
|---|----------|-------|---------|
| 1 | `inception/` | **rh-qs-discovery** | Interview user → produce PRD |
| 2 | `architecture/` | **rh-qs-architect** | Map PRD → Red Hat AI features + ai-architecture-charts + diagram |
| 3 | `github/` | **rh-qs-scaffold** | Create GitHub repo with CI/CD, linting, testing, directory structure |
| 4 | `implementation/` | **rh-qs-implement** | Code the minimal vertical slice (FastAPI, React, DB, RAG) |
| 5 | `deployment/` | **rh-qs-deploy** | Wire Helm subcharts, compose.yml, Containerfiles |
| 6 | `documentation/` | **rh-qs-document** | Generate README and catalog documentation |
| 7 | `shipping/` | **rh-qs-ship** | Create PR, draft blog post, update backlog |

## Utility Skills (3)

| Category | Skill | Purpose |
|----------|-------|---------|
| `github/` | **rh-qs-gh-backlog-reader** | Read and filter GitHub issues backlog |
| `github/` | **rh-qs-gh-issue-creator** | Create quickstart suggestion issues |
| `github/` | **rh-qs-pipeline-grooming** | Backlog grooming and readiness scoring |

## Validate and sync

| Command | Purpose |
|---------|---------|
| `make skills-validate` | Layout and minimal frontmatter |
| `make skills-spec-validate` | agentskills.io spec (skill-validator) |
| `make skills-sync` | Symlinks into `.cursor/`, `.claude/`, `.codex/`, `.gemini/` |
| `make skills` | Validate + spec + sync |
| `make skills-check` | CI parity (validate + spec + sync + count) |

## Authoring a new skill

1. Pick a category (or create one if none fits)
2. Choose a skill id: `rh-qs-<descriptive-name>`
3. Create `core/skills/<category>/rh-qs-<name>/SKILL.md` with frontmatter:
   ```yaml
   ---
   name: rh-qs-my-new-skill
   description: What it does and when to use it.
   ---
   ```
4. `name` must match the directory name exactly
5. Run `make skills-check`
6. Update this README and [AGENTS.md](../../AGENTS.md) routing table

See [docs/skills-development.md](../../docs/skills-development.md) for details.
