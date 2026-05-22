#!/usr/bin/env bash
# validate-skills-spec.sh — Validate skills against agentskills.io via skill-validator.
# https://github.com/agent-ecosystem/skill-validator
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SKILLS_DIR="$ROOT_DIR/core/skills"

if ! command -v skill-validator >/dev/null 2>&1; then
  echo "ERROR: skill-validator not found."
  echo "Install:"
  echo "  make skills-validator-install-go"
  echo "  make skills-validator-install-brew"
  echo "See docs/skills-development.md"
  exit 1
fi

STRICT="${SKILL_VALIDATOR_STRICT:-1}"
# Claude Code / Cursor extended frontmatter (allowed-tools, disable-model-invocation, etc.)
EXTRA_FRONTMATTER="${SKILL_VALIDATOR_ALLOW_EXTRA_FRONTMATTER:-1}"

args=(validate structure)
if [ "$STRICT" = "1" ]; then
  args+=(--strict)
fi
if [ "$EXTRA_FRONTMATTER" = "1" ]; then
  args+=(--allow-extra-frontmatter)
fi

failed=0
count=0

while IFS= read -r -d '' skill_md; do
  count=$((count + 1))
  skill_dir=$(dirname "$skill_md")
  rel="${skill_dir#"$SKILLS_DIR"/}"
  echo ""
  echo "── $rel"
  if ! skill-validator "${args[@]}" "$skill_dir"; then
    failed=$((failed + 1))
  fi
done < <(find "$SKILLS_DIR" -name SKILL.md -print0)

if [ "$count" -eq 0 ]; then
  echo "ERROR: no SKILL.md files under $SKILLS_DIR"
  exit 1
fi

if [ "$failed" -gt 0 ]; then
  echo ""
  echo "❌ skill-validator failed for $failed of $count skill(s)"
  exit 1
fi

echo ""
echo "✅ skill-validator passed for $count skill(s) (agentskills.io spec)"
