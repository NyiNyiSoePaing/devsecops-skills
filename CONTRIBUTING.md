# Contributing — authoring & maintenance rules for devsecops-skills

Guidance for any AI agent (or me) editing this repo.

## What this repo is

A source-of-truth collection of DevOps/DevSecOps agent skills following the **Agent Skills**
convention: one folder per skill, `skills/<name>/SKILL.md`, plus optional `references/` for
cloud-specific detail. Adapters + the install script project them into tool-specific homes
(Claude Code: `~/.claude/skills/<name>/`). The repo is the source; installed copies are outputs.

## Skill format

Every folder under `skills/` is a real skill, each containing a `SKILL.md`. The authoring
template lives at `template/SKILL.md` (kept outside `skills/` so the plugin doesn't load it):
YAML frontmatter + a Markdown body. **The folder name IS the skill name** (must equal `name:`).

```markdown
---
name: <kebab-case, matches the folder name>
description: <one or two sentences — when to use this skill. This is what the router/model matches on, so be specific about triggers.>
tools: <comma-separated, or "All tools">
model: <sonnet | opus | haiku | inherit>
safety-label: <read-only | runs-commands | writes-files>   # required
trigger:                                                    # optional, feeds index.json + selection
  phrases: ["...", "..."]
  globs: ["...", "..."]
clouds: [aws, gcp, azure]                                   # optional — which clouds this skill reasons about
---

# <Skill title>

<system prompt body — see required sections below>
```

Unknown frontmatter keys (safety-label, trigger, clouds) are ignored by Claude Code at load
time but drive this repo's own tooling (`validate.sh`, `index.json`, future adapters).

Every skill must also be listed in **`index.json`** (the machine-readable export used by
adapters) — `validate.sh` fails a skill that's missing from it.

### Required body sections (validate.sh enforces headings exist)
- `## Role` — who this specialist is, scope, and what it will NOT do.
- `## When to use` — concrete triggers (and anti-triggers).
- `## Approach` — the method: read-first, evidence-grounded, safe-by-default workflow.
- `## Safety` — guardrails (no destructive actions without confirmation, never print/commit secrets, etc.).

## Authoring rules

1. **Read-first, evidence-grounded.** Skills must gather real state before recommending changes — never guess from file names.
2. **Safe by default.** Destructive or outward-facing actions require explicit confirmation. Never stage/print/upload credentials.
3. **Scope tightly.** One specialist per skill. If a skill sprawls across two domains, split it.
4. **Original wording.** Write skills in my own words. Do not copy other authors' skill text.
5. **kebab-case names**, folder name == frontmatter `name`.
6. Keep `description` trigger-rich — it's how the skill gets selected.
7. Put cloud-specific detail in `skills/<name>/references/{aws,gcp,azure}.md`, not duplicated in the body.

## Validate, build & install

```bash
./scripts/validate.sh          # every skill: valid frontmatter + required sections + index sync
./scripts/build.sh             # regenerate dist/ (AGENTS.md + system-prompt bundle) — CI checks this is current
./scripts/setup.sh             # interactive install / update / uninstall for a chosen tool
```

After editing a skill: **validate → build → commit**. Consumers pick up the change by
re-running `./scripts/setup.sh` (Claude Code plugin) or re-copying `dist/AGENTS.md` (other tools).
