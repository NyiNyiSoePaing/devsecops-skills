#!/usr/bin/env bash
# update.sh — pull the latest published version of this plugin into Claude Code.
#
# Claude Code has no dedicated `plugin update` command, and `marketplace update` +
# reinstall leaves the installed copy pinned to the version it first pulled. This does a
# clean remove → re-add → install so the new version actually lands.
set -uo pipefail

MARKETPLACE="devsecops-skills"
REPO="NyiNyiSoePaing/devsecops-skills"
PLUGIN="devsecops-skills@devsecops-skills"

command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found on PATH" >&2; exit 1; }

echo "Updating ${PLUGIN} from ${REPO} ..."
claude plugin marketplace remove "$MARKETPLACE" 2>/dev/null || true   # ignore if not added yet
claude plugin marketplace add "$REPO"
claude plugin install "$PLUGIN"

echo
echo "Installed version:"
claude plugin list 2>/dev/null | grep -A1 "$MARKETPLACE" | head -2
echo
echo "Done. Restart Claude Code (or start a new session) to load the new version."
