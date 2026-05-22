# Skills development guide

Quickstart Factory skills live under `core/skills/<category>/rh-qs-<name>/SKILL.md`. They follow the [Agent Skills](https://agentskills.io) open standard (also used by [Cursor](https://cursor.com/docs/skills)).

## Skill namespacing (`rh-qs-`)

All factory skills share the prefix **`rh-qs-`** (Red Hat Quickstart). The prefix is part of both the **directory name** and the frontmatter **`name`** field.

```
core/skills/
  github/
    rh-qs-gh-backlog-reader/     ← skill id = rh-qs-gh-backlog-reader
      SKILL.md                   ← name: rh-qs-gh-backlog-reader
```

After `make skills-sync`, Cursor loads `.cursor/skills/rh-qs-gh-backlog-reader` as a symlink to that folder. In chat, invoke or reference the skill by its full id (`rh-qs-gh-backlog-reader`), not the short suffix (`gh-backlog-reader`).

| Do | Don't |
|----|--------|
| `name: rh-qs-helm-add-minio` | `name: helm-add-minio` |
| `rh-qs-gh-backlog-reader --summary` in docs | `gh-backlog-reader` alone (ambiguous) |
| Hyphens: `rh-qs-my-skill` | Underscores: `rh_qs_my_skill` (fails spec validation) |

New skills **must** use `rh-qs-<descriptive-name>`. Marketplace imports under `core/skills/marketplace/` may keep upstream naming until explicitly prefixed.

See also [core/skills/README.md](../core/skills/README.md#skill-namespacing-rh-qs-).

## Install skill-validator

Spec validation uses [skill-validator](https://github.com/agent-ecosystem/skill-validator). CI pins **v1.5.6**; match that locally when debugging CI failures.

### Option A — Go (Linux, macOS, Windows; matches CI)

```bash
make skills-validator-install-go
```

Equivalent:

```bash
go install github.com/agent-ecosystem/skill-validator/cmd/skill-validator@v1.5.6
export PATH="$(go env GOPATH)/bin:$PATH"
skill-validator --version
```

Requires [Go](https://go.dev/dl/) 1.22+.

### Option B — Homebrew (macOS or Linux with Homebrew)

```bash
make skills-validator-install-brew
```

Equivalent:

```bash
brew install agent-ecosystem/tap/skill-validator
skill-validator --version
```

### List install commands without running them

```bash
make skills-validator-install
```

## Validate skills

| Command | What it checks |
|---------|----------------|
| `make skills-validate` | Repo layout: `core/skills/<category>/<skill-name>/SKILL.md`, lines `name:` and `description:` present |
| `make skills-spec-validate` | agentskills.io via `skill-validator`: YAML frontmatter, `name` matches folder, code fences, tokens, internal links, `scripts/` references |
| `make skills` | Both validators, then symlink into `.cursor/`, `.claude/`, `.codex/`, `.gemini/` |
| `make skills-check` | Same as CI: validate + spec + sync + symlink count |

Run a single skill manually:

```bash
skill-validator validate structure --strict core/skills/github/rh-qs-gh-backlog-reader/
```

## Sync skills to AI clients

```bash
make skills-sync
```

Runs `core/scripts/sync-clients.sh`, which symlinks each skill by **name** into client skill directories (for example `.cursor/skills/rh-qs-gh-backlog-reader` → `core/skills/github/rh-qs-gh-backlog-reader`).

Client dirs are gitignored; sync is local only.

## CI

[`.github/workflows/sync-skills.yaml`](../.github/workflows/sync-skills.yaml) on pull requests and pushes to `main` / `dev`:

1. Installs `skill-validator@v1.5.6` with `go install`
2. `validate-skills.sh` + `validate-skills-spec.sh`
3. `sync-clients.sh` smoke test

After merge to `main` or `dev`, the workflow may also commit synced `showroom*` skills into `core/skills/marketplace/` from `rhdp-skills-marketplace`.

## Authoring a new skill

1. Pick a category from [SKILLS_OVERVIEW.md](../SKILLS_OVERVIEW.md) (for example `deployment/`).
2. Choose a skill id: `rh-qs-<descriptive-name>` (for example `rh-qs-helm-add-minio`).
3. Create `core/skills/<category>/rh-qs-<descriptive-name>/SKILL.md`:

   ```yaml
   ---
   name: rh-qs-my-new-skill
   description: What it does and when to use it. Keep this discoverable for the agent.
   ---
   ```

4. `name` must match the directory name exactly (`rh-qs-my-new-skill`).
5. Run `make skills-check`, then `make skills-sync` so local clients pick up the new skill.
6. Add a row to [core/skills/README.md](../core/skills/README.md) and a routing line in [AGENTS.md](../AGENTS.md) if the skill is operational.

Optional directories inside the skill folder: `scripts/`, `references/`, `assets/` (see agentskills.io).

## Related docs

- [core/skills/README.md](../core/skills/README.md) — skill index by category
- [SKILLS_OVERVIEW.md](../SKILLS_OVERVIEW.md) — planned pipeline skills
