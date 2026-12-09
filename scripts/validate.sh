#!/usr/bin/env bash
# validate.sh — validate every skill: SKILL.md frontmatter + required sections + index sync.
# Skill layout: skills/<name>/SKILL.md (+ optional references/, scripts).
set -uo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
fail=0

for dir in "$SKILLS_DIR"/*/; do
  name="$(basename "$dir")"
  [ "$name" = "_TEMPLATE" ] && continue
  f="$dir/SKILL.md"
  errs=()

  if [ ! -f "$f" ]; then
    echo "FAIL $name"
    echo "       - missing SKILL.md"
    fail=1
    continue
  fi

  # frontmatter
  head -1 "$f" | grep -q '^---$' || errs+=("missing opening frontmatter ---")
  for key in name description; do
    grep -qE "^$key:" "$f" || errs+=("missing frontmatter key: $key")
  done
  grep -qE "^safety-label:" "$f" || errs+=("missing frontmatter key: safety-label")

  # folder name must match name:
  name_val="$(grep -m1 '^name:' "$f" | sed 's/^name: *//; s/ *$//')"
  [ "$name_val" = "$name" ] || errs+=("name ($name_val) != folder ($name)")

  # required sections
  for sec in "## Role" "## When to use" "## Approach" "## Safety"; do
    grep -qF "$sec" "$f" || errs+=("missing section: $sec")
  done

  # must be listed in index.json
  if [ -f "$REPO_DIR/index.json" ]; then
    grep -q "\"$name\"" "$REPO_DIR/index.json" || errs+=("not listed in index.json")
  fi

  if [ "${#errs[@]}" -eq 0 ]; then
    echo "OK   $name"
  else
    echo "FAIL $name"
    for e in "${errs[@]}"; do echo "       - $e"; done
    fail=1
  fi
done

[ "$fail" -eq 0 ] && echo "All skills valid." || echo "Validation failed."
exit $fail
