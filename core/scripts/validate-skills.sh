#!/usr/bin/env bash
# validate-skills.sh — Verify core/skills layout and minimal SKILL.md metadata.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SKILLS_DIR="$ROOT_DIR/core/skills"
errors=0
count=0

while IFS= read -r -d '' skill_md; do
  count=$((count + 1))
  rel_dir="${skill_md#"$SKILLS_DIR"/}"
  rel_dir="${rel_dir%/SKILL.md}"
  # Expect <category>/<skill-name> (exactly one category + one skill directory)
  if ! echo "$rel_dir" | grep -qE '^[^/]+/[^/]+$'; then
    echo "ERROR: core/skills/$rel_dir/SKILL.md — expected core/skills/<category>/<skill-name>/SKILL.md"
    errors=$((errors + 1))
    continue
  fi
  if ! grep -q '^name:' "$skill_md" || ! grep -q '^description:' "$skill_md"; then
    echo "ERROR: core/skills/$rel_dir/SKILL.md — missing 'name:' or 'description:' in frontmatter"
    errors=$((errors + 1))
  fi
done < <(find "$SKILLS_DIR" -name SKILL.md -print0)

if [ "$count" -eq 0 ]; then
  echo "ERROR: no SKILL.md files under $SKILLS_DIR"
  exit 1
fi

if [ "$errors" -gt 0 ]; then
  echo "❌ $errors skill validation error(s) ($count skills checked)"
  exit 1
fi

echo "✅ Validated $count skills under core/skills/"
