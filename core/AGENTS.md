# Core

Contains the skills and sync script for the Quickstart Factory.

## Skills

All skills live in `core/skills/<category>/rh-qs-<skill-name>/`. Each skill id is prefixed with **`rh-qs-`** for namespacing (see `core/skills/README.md`). Each folder has a `SKILL.md` defining its purpose and usage.

## Sync

After adding or modifying skills, run:

```bash
make skills
```

This creates symlinks in `.claude/`, `.codex/`, `.cursor/`, and `.gemini/` so AI clients can discover the skills.
