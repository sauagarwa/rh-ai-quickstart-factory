# Quickstart Factory Skills

Skills are organized as `core/skills/<category>/<skill-name>/SKILL.md`. See [SKILLS_OVERVIEW.md](../../SKILLS_OVERVIEW.md) for the full pipeline design.

## Skill namespacing (`rh-qs-`)

Every Quickstart Factory skill uses the **`rh-qs-`** prefix (**R**ed **H**at **Q**uick**s**tart) so factory skills stay distinct from other Agent Skills in the same Cursor, Claude, or Copilot session.

| Concept | Example |
|---------|---------|
| **Prefix** | `rh-qs-` |
| **Category folder** | `github/`, `deployment/`, `openshift-ai/` (not prefixed) |
| **Skill directory + `name:`** | `rh-qs-gh-backlog-reader` |
| **On disk** | `core/skills/github/rh-qs-gh-backlog-reader/SKILL.md` |
| **After `make skills-sync`** | `.cursor/skills/rh-qs-gh-backlog-reader` → symlink to the path above |

**Rules**

- The YAML `name:` in frontmatter **must match** the skill directory name exactly.
- Use **hyphens only** in `name` (agentskills.io / `skill-validator` do not allow underscores).
- When referring to another factory skill in prose or workflows, use the full prefixed name (for example `rh-qs-blog-writer`, not `blog-writer`).
- **Exception:** skills auto-synced under `marketplace/` from [rhdp-skills-marketplace](https://github.com/rh-ai-quickstart/rhdp-skills-marketplace) keep their upstream names unless we rename them on import.

**Why namespace?**

- Avoids collisions with generic skill names (`blog-writer`, `orchestrator`) from other plugins or repos.
- Makes routing in [AGENTS.md](../../AGENTS.md) unambiguous.
- Surfaces clearly in the agent skill list which capabilities belong to Quickstart Factory.

Sync to AI clients (local): `make skills` or `make skills-sync` (symlinks use the prefixed skill **name**).

**Full guide:** [docs/skills-development.md](../../docs/skills-development.md)

### Install skill-validator

```bash
# Go (pinned to CI version v1.5.6)
make skills-validator-install-go

# Homebrew
make skills-validator-install-brew
```

### Validate and sync

| Command | Purpose |
|---------|---------|
| `make skills-validate` | Layout and minimal frontmatter |
| `make skills-spec-validate` | agentskills.io spec ([skill-validator](https://github.com/agent-ecosystem/skill-validator)) |
| `make skills-sync` | Symlinks into `.cursor/`, `.claude/`, `.codex/`, `.gemini/` |
| `make skills` | Validate + spec + sync |
| `make skills-check` | CI parity |

CI: [.github/workflows/sync-skills.yaml](../../.github/workflows/sync-skills.yaml) runs both validators on PRs; on **push to `main` or `dev`** it also syncs `showroom*` skills from `rhdp-skills-marketplace` into `core/skills/marketplace/`.

## Implemented skills

| Category | Skill | Purpose |
|----------|-------|---------|
| `github/` | **rh-qs-gh-backlog-reader** | Read and filter the GitHub issues backlog |
| `github/` | **rh-qs-gh-issue-creator** | Create `[Quickstart suggestion]` issues |
| `github/` | **rh-qs-gh-pr-creator** | Open a PR from branch, last commit, or staged/unstaged changes |
| `github/` | **rh-qs-pipeline-grooming** | Backlog grooming and readiness scoring |
| `blog/` | **rh-qs-blog-writer** | Blog post drafts for completed quickstarts |
| `inception/` | **rh-qs-quickstart-identifier** | Gap analysis vs industry/technology targets |
| `implementation/` | **rh-qs-quickstart-create-from-template** | Scaffold a quickstart from the template |
| `documentation/` | **rh-qs-quickstart-create-readme** | Author README from implementation |
| `documentation/` | **rh-qs-quickstart-update-readme** | Update existing quickstart README |
| `deployment/` | **rh-qs-helm-add-minio** | Add MinIO subchart via ai-architecture-charts |
| `deployment/` | **rh-qs-helm-add-llamastack** | Add Llama Stack / RAG Helm subcharts |
| `architecture/` | **rh-qs-architecture-diagram** | Repo-based Mermaid architecture diagram |

## Scaffold skills (stubs)

| Category | Skills |
|----------|--------|
| `inception/` | rh-qs-idea-inception |
| `requirements/` | rh-qs-prd-generator |
| `architecture/` | rh-qs-architecture-design |
| `repository/` | rh-qs-repo-bootstrap |
| `github/` | rh-qs-github-project-management |
| `implementation/` | rh-qs-implementation-planner, rh-qs-backend-implementation, rh-qs-frontend-implementation |
| `deployment/` | rh-qs-local-deployment, rh-qs-openshift-deployment |
| `openshift-ai/` | rh-qs-openshift-ai-integration, rh-qs-rag-architecture, rh-qs-agentic-ai, rh-qs-gpu-optimization, rh-qs-model-serving |
| `testing/` | rh-qs-testing-validation |
| `documentation/` | rh-qs-documentation-generator, rh-qs-quickstart-author |
| `blog/` | rh-qs-demo-script |
| `cicd/` | rh-qs-cicd-automation |
| `release/` | rh-qs-release-management |
| `observability/` | rh-qs-observability |
| `security/` | rh-qs-security-compliance |
| `orchestration/` | rh-qs-orchestrator |
| `marketplace/` | *(optional)* `showroom*` skills auto-synced from [rhdp-skills-marketplace](https://github.com/rh-ai-quickstart/rhdp-skills-marketplace) via `.github/workflows/sync-skills.yaml` |
