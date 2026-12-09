#!/usr/bin/env bash
# setup.sh — one-stop installer for devsecops-skills across AI tools.
# Asks which tool you want, then installs it — or updates/uninstalls if it's already set up.
set -uo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
MARKETPLACE="devsecops-skills"
REPO="NyiNyiSoePaing/devsecops-skills"
PLUGIN="devsecops-skills@devsecops-skills"
CODEX_SKILLS="${CODEX_HOME:-$HOME/.codex}/skills"

ask() { printf '%s' "$1"; read -r REPLY; }
our_skills() { for d in "$SKILLS_DIR"/*/; do basename "$d"; done; }

# ---- Claude Code (plugin) ----
setup_claude() {
  command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found on PATH."; return 1; }
  if claude plugin list 2>/dev/null | grep -q "$MARKETPLACE"; then
    echo "Claude Code: plugin already installed."
    ask "Update to latest or exit? [u/x]: "
    case "$REPLY" in
      u|U)
        claude plugin marketplace remove "$MARKETPLACE" 2>/dev/null || true
        claude plugin marketplace add "$REPO"
        claude plugin install "$PLUGIN"
        echo "✔ Updated. Restart Claude Code to load it." ;;
      *) echo "No changes." ;;
    esac
  else
    claude plugin marketplace add "$REPO"
    claude plugin install "$PLUGIN"
    echo "✔ Installed. Restart Claude Code to load it."
  fi
}

# ---- Codex (native skills — same SKILL.md format, lazy-loaded) ----
setup_codex() {
  [ -d "$(dirname "$CODEX_SKILLS")" ] || { echo "error: Codex home not found at $(dirname "$CODEX_SKILLS") — is Codex installed? (set CODEX_HOME if elsewhere)"; return 1; }
  mkdir -p "$CODEX_SKILLS"
  if [ -d "$CODEX_SKILLS/devsecops-router" ]; then
    echo "Codex: skills already installed in $CODEX_SKILLS."
    ask "Update (re-copy) or exit? [u/x]: "
    case "$REPLY" in u|U) ;; *) echo "No changes."; return 0 ;; esac
  fi
  for n in $(our_skills); do rm -rf "${CODEX_SKILLS:?}/$n"; cp -R "$SKILLS_DIR/$n" "$CODEX_SKILLS/"; done
  echo "✔ Installed $(our_skills | wc -l | tr -d ' ') skills into $CODEX_SKILLS (lazy-loaded). Available on your next Codex turn."
}

# ---- OpenCode / Gemini CLI / Copilot (AGENTS.md into a project) ----
setup_agents_md() {
  local src="$REPO_DIR/dist/AGENTS.md"
  [ -f "$src" ] || { echo "error: $src missing — run ./scripts/build.sh first."; return 1; }
  ask "Target project directory [current dir]: "
  local target="${REPLY:-.}" dest
  [ -d "$target" ] || { echo "error: '$target' is not a directory."; return 1; }
  dest="$target/AGENTS.md"
  if [ -f "$dest" ]; then
    ask "$dest exists. Overwrite or exit? [o/x]: "
    case "$REPLY" in o|O) ;; *) echo "No changes."; return 0 ;; esac
  fi
  cp "$src" "$dest"
  echo "✔ Wrote $dest — OpenCode / Gemini CLI / Copilot will load it from that project root."
  echo "  (For a cheap always-on global file, copy dist/AGENTS.lite.md instead.)"
}

# ---- Chat apps / APIs ----
setup_chat_bundle() {
  local src="$REPO_DIR/dist/devsecops-skills.system.md"
  [ -f "$src" ] || { echo "error: $src missing — run ./scripts/build.sh first."; return 1; }
  echo "Paste this file into a ChatGPT Custom GPT / Gemini Gem (Instructions), or send it as the"
  echo "system prompt via API (ChatGPT / Gemini / DeepSeek):"
  echo "  $src"
  if command -v pbcopy >/dev/null 2>&1; then
    ask "Copy it to your clipboard now? [y/N]: "
    case "$REPLY" in y|Y) pbcopy < "$src"; echo "✔ Copied to clipboard." ;; esac
  fi
}

uninstall() {
  cat <<'U'
Uninstall from which tool?
  1) Claude Code                 (remove the plugin + marketplace)
  2) Codex                       (remove our skills from ~/.codex/skills/)
  3) OpenCode / Gemini CLI / Copilot   (delete AGENTS.md from a project)
  4) ChatGPT / Gemini / DeepSeek (how to remove the Custom GPT / Gem)
  q) Back
U
  ask "Choice [1/2/3/4/q]: "
  case "$REPLY" in
    1)
      command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found."; return 1; }
      if claude plugin list 2>/dev/null | grep -q "$MARKETPLACE"; then
        claude plugin marketplace remove "$MARKETPLACE"; echo "✔ Removed. Restart Claude Code."
      else echo "Not installed — nothing to remove."; fi ;;
    2)
      local n removed=0
      for n in $(our_skills); do [ -d "$CODEX_SKILLS/$n" ] && { rm -rf "${CODEX_SKILLS:?}/$n"; removed=$((removed+1)); }; done
      echo "✔ Removed $removed skill(s) from $CODEX_SKILLS (left Codex's .system/ and others intact)." ;;
    3)
      ask "Project directory holding AGENTS.md [current dir]: "
      local dest="${REPLY:-.}/AGENTS.md"
      if [ -f "$dest" ]; then
        ask "Delete $dest? [y/N]: "
        case "$REPLY" in y|Y) rm -f "$dest"; echo "✔ Deleted $dest." ;; *) echo "No changes." ;; esac
      else echo "No AGENTS.md there — nothing to remove."; fi ;;
    4)
      echo "Nothing stored locally — remove it in the app: ChatGPT (delete the Custom GPT),"
      echo "Gemini (delete the Gem), DeepSeek/API (stop sending the system prompt)." ;;
    *) : ;;
  esac
}

cat <<'BANNER'
devsecops-skills — setup

Which AI tool do you want to set up?
  1) Claude Code                       (plugin: install or update)
  2) Codex                             (native skills → ~/.codex/skills/, lazy-loaded)
  3) OpenCode / Gemini CLI / Copilot   (drop AGENTS.md into a project)
  4) ChatGPT / Gemini / DeepSeek       (system-prompt bundle to paste)
  5) Uninstall                         (remove from a tool)
  q) Quit
BANNER

ask "Choice [1/2/3/4/5/q]: "
case "$REPLY" in
  1) setup_claude ;;
  2) setup_codex ;;
  3) setup_agents_md ;;
  4) setup_chat_bundle ;;
  5) uninstall ;;
  q|Q|"") echo "Bye." ;;
  *) echo "Unknown choice: $REPLY"; exit 1 ;;
esac
