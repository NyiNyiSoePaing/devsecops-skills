#!/usr/bin/env bash
# setup.sh — one-stop installer for devsecops-skills across AI tools.
# Asks which tool you want, then installs it — or updates/exits if it's already set up.
set -uo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MARKETPLACE="devsecops-skills"
REPO="NyiNyiSoePaing/devsecops-skills"
PLUGIN="devsecops-skills@devsecops-skills"

ask() { printf '%s' "$1"; read -r REPLY; }

setup_claude() {
  command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found on PATH."; return 1; }
  if claude plugin list 2>/dev/null | grep -q "$MARKETPLACE"; then
    ver="$(claude plugin list 2>/dev/null | grep -A2 "$MARKETPLACE" | grep -i 'version' | head -1 | tr -d ' ')"
    echo "Claude Code: plugin already installed (${ver:-version unknown})."
    ask "Update to latest or exit? [u/x]: "
    case "$REPLY" in
      u|U)
        claude plugin marketplace remove "$MARKETPLACE" 2>/dev/null || true
        claude plugin marketplace add "$REPO"
        claude plugin install "$PLUGIN"
        echo "✔ Updated. Restart Claude Code (or start a new session) to load it." ;;
      *) echo "No changes." ;;
    esac
  else
    echo "Claude Code: installing plugin…"
    claude plugin marketplace add "$REPO"
    claude plugin install "$PLUGIN"
    echo "✔ Installed. Restart Claude Code (or start a new session) to load it."
  fi
}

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
  echo "✔ Wrote $dest — Codex / OpenCode / Gemini CLI / Copilot will load it from that project."
}

setup_chat_bundle() {
  local src="$REPO_DIR/dist/devsecops-skills.system.md"
  [ -f "$src" ] || { echo "error: $src missing — run ./scripts/build.sh first."; return 1; }
  echo "Paste this file's contents into a ChatGPT Custom GPT / Gemini Gem (Instructions),"
  echo "or send it as the system prompt via API (ChatGPT / Gemini / DeepSeek):"
  echo "  $src"
  if command -v pbcopy >/dev/null 2>&1; then
    ask "Copy it to your clipboard now? [y/N]: "
    case "$REPLY" in y|Y) pbcopy < "$src"; echo "✔ Copied to clipboard." ;; esac
  fi
}

uninstall() {
  cat <<'U'
Uninstall from which tool?
  1) Claude Code                               (remove the plugin + marketplace)
  2) Codex / OpenCode / Gemini CLI / Copilot   (delete AGENTS.md from a project)
  3) ChatGPT / Gemini / DeepSeek               (how to remove the Custom GPT / Gem)
  q) Back
U
  ask "Choice [1/2/3/q]: "
  case "$REPLY" in
    1)
      command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found."; return 1; }
      if claude plugin list 2>/dev/null | grep -q "$MARKETPLACE"; then
        claude plugin marketplace remove "$MARKETPLACE"   # removing the marketplace uninstalls its plugin
        echo "✔ Removed plugin + marketplace. Restart Claude Code to drop it."
      else
        echo "Not installed — nothing to remove."
      fi ;;
    2)
      ask "Project directory holding AGENTS.md [current dir]: "
      local target="${REPLY:-.}" dest="${REPLY:-.}/AGENTS.md"
      if [ -f "$dest" ]; then
        ask "Delete $dest? [y/N]: "
        case "$REPLY" in y|Y) rm -f "$dest"; echo "✔ Deleted $dest." ;; *) echo "No changes." ;; esac
      else
        echo "No AGENTS.md in '$target' — nothing to remove."
      fi ;;
    3)
      echo "Nothing is stored locally. Remove it in the app:"
      echo "  ChatGPT — delete the Custom GPT (My GPTs), or clear the project's custom instructions."
      echo "  Gemini  — delete the Gem."
      echo "  DeepSeek / API — just stop sending the system prompt." ;;
    *) : ;;
  esac
}

cat <<'BANNER'
devsecops-skills — setup

Which AI tool do you want to set up?
  1) Claude Code                               (plugin: install or update)
  2) Codex / OpenCode / Gemini CLI / Copilot   (drop AGENTS.md into a project)
  3) ChatGPT / Gemini / DeepSeek               (system-prompt bundle to paste)
  4) Uninstall                                 (remove from a tool)
  q) Quit
BANNER

ask "Choice [1/2/3/4/q]: "
case "$REPLY" in
  1) setup_claude ;;
  2) setup_agents_md ;;
  3) setup_chat_bundle ;;
  4) uninstall ;;
  q|Q|"") echo "Bye." ;;
  *) echo "Unknown choice: $REPLY"; exit 1 ;;
esac
