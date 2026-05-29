# Core

Contains the skills and scripts for the Quickstart Factory.

## Skills

All skills live in `core/skills/<category>/<skill-name>/`. Each has a `SKILL.md` defining its purpose and usage.

10 skills total: 7 pipeline + 3 utility. See [core/skills/README.md](skills/README.md) for the full index.

## Sync

After adding or modifying skills, run:

```bash
make skills
```

This validates layout + spec, then creates symlinks in `.claude/`, `.codex/`, `.cursor/`, and `.gemini/` so AI clients can discover the skills.
