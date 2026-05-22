#!/usr/bin/env bash
# sync-clients.sh — Sync core skills to AI client directories as symlinks.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SKILLS_DIR="$ROOT_DIR/core/skills"
CLIENTS=(.claude .codex .cursor .gemini)

for client in "${CLIENTS[@]}"; do
  target="$ROOT_DIR/$client/skills"
  mkdir -p "$target"

  # Clean old symlinks
  for link in "$target"/*; do
    [ -L "$link" ] && rm -f "$link"
  done

  # Link each skill (category/<skill-name>/SKILL.md)
  while IFS= read -r -d '' skill_md; do
    skill_dir=$(dirname "$skill_md")
    name=$(basename "$skill_dir")
    ln -sf "$skill_dir" "$target/$name"
    echo "  ✓ $client/skills/$name"
  done < <(find "$SKILLS_DIR" -name SKILL.md -print0)
done

echo "✅ Sync complete."
