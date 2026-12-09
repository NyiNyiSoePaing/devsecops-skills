# Claude Code adapter

Claude Code loads skills from `~/.claude/skills/<name>/SKILL.md` (user scope) or
`.claude/skills/<name>/SKILL.md` (project scope). Each skill folder's `SKILL.md`
frontmatter (`name`, `description`) plus its body — and any bundled `references/` /
scripts — become an available skill.

Our `skills/<name>/` folders are already in that exact shape, so the adapter is a straight
folder copy — `../../scripts/install.sh` does it. No transformation needed for Claude Code.

- **User scope (default):** `install.sh` copies each skill folder to `~/.claude/skills/` → available in every project.
- **Project scope:** `CLAUDE_SKILLS_DIR=<repo>/.claude/skills ./scripts/install.sh` to scope to one project.

Edits in this repo are **not live** until re-installed — the installed copy is what Claude
reads. After `install.sh`, start a new Claude Code session to pick up changes.

Future adapters (`../codex/`, `../opencode/`) will transform the same `skills/<name>/SKILL.md`
into those tools' formats (`AGENTS.md` / Agent Skills via `npx skills`), driven by `index.json`,
so skills stay authored once here.
