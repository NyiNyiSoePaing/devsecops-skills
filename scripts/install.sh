#!/usr/bin/env bash
# install.sh — install skills into Claude Code's skills dir.
# Each skill is a folder skills/<name>/ (SKILL.md + optional references/, scripts).
# Usage: ./scripts/install.sh [skill-name]   (no arg = install all)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

mkdir -p "$DEST"

install_one() {
  local dir="$1"
  local name
  name="$(basename "$dir")"
  [ "$name" = "_TEMPLATE" ] && return 0
  [ -f "$dir/SKILL.md" ] || { echo "  skip (no SKILL.md): $name"; return 0; }
  rm -rf "${DEST:?}/$name"
  cp -R "$dir" "$DEST/$name"
  echo "  installed: $name -> $DEST/$name/"
}

if [ "$#" -ge 1 ]; then
  dir="$SKILLS_DIR/$1"
  [ -d "$dir" ] || { echo "error: skill not found: $dir" >&2; exit 1; }
  echo "Installing 1 skill into $DEST:"
  install_one "$dir"
else
  echo "Installing all skills into $DEST:"
  for dir in "$SKILLS_DIR"/*/; do
    install_one "$dir"
  done
fi

echo "Done. Start a new Claude Code session to pick up changes."
