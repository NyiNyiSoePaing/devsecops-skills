# devsecops-skills

My own collection of specialized DevOps / DevSecOps agent skills for AI coding tools
(Claude Code first; Codex / OpenCode adapters planned). Each skill is a focused
infrastructure specialist — Terraform, Kubernetes, FinOps, security, CI/CD — authored
for the stacks I actually run (AWS, GCP/GKE, Azure/AKS, Helm, ArgoCD, Cloudflare).

Skills follow the **Agent Skills** convention: one folder per skill with a `SKILL.md`
(and optional `references/` for cloud-specific detail).

![validate](https://github.com/NyiNyiSoePaing/devsecops-skills/actions/workflows/validate.yml/badge.svg)

## Install (Claude Code)

```bash
./scripts/install.sh          # copy all skills into ~/.claude/skills/
./scripts/install.sh finops-engineer   # install a single skill
./scripts/validate.sh         # validate every skill (frontmatter + required sections + index sync)
```

Claude Code loads skills from `~/.claude/skills/<name>/SKILL.md`. The install script copies
each skill folder there — **edits in this repo are not live until you re-run install.**

## Layout

```
devsecops-skills/
├── skills/                        # one folder per skill (source of truth)
│   ├── _TEMPLATE/SKILL.md         # copy this folder to author a new skill
│   ├── finops-engineer/
│   │   ├── SKILL.md               # the skill definition
│   │   └── references/            # (optional) cloud-specific detail: aws.md, gcp.md, azure.md
│   ├── kubernetes-engineer/SKILL.md
│   └── ... (10 skills)
├── index.json                     # machine-readable export of all skills (for adapters)
├── adapters/
│   └── claude-code/               # how skills map to Claude Code
├── scripts/
│   ├── install.sh                 # skills/ → ~/.claude/skills/
│   └── validate.sh                # validate skill folders
├── .claude-plugin/plugin.json     # plugin manifest
├── AGENTS.md                      # authoring rules + conventions
├── LICENSE
└── README.md
```

## Skills (18)

| Skill | Safety | Clouds |
|---|---|---|
| devsecops-router | read-only | aws, gcp, azure |
| kubernetes-engineer | runs-commands | aws, gcp, azure |
| terraform-engineer | runs-commands | aws, gcp, azure |
| docker-engineer | writes-files | aws, gcp, azure |
| helm-engineer | runs-commands | aws, gcp, azure |
| argocd-gitops-engineer | runs-commands | aws, gcp, azure |
| github-actions-engineer | writes-files | aws, gcp, azure |
| gitlab-ci-engineer | writes-files | aws, gcp, azure |
| aws-cloud-engineer | runs-commands | aws |
| azure-cloud-engineer | runs-commands | azure |
| gcp-cloud-engineer | runs-commands | gcp |
| cloudflare-edge-engineer | writes-files | — |
| observability-engineer | writes-files | aws, gcp, azure |
| database-reliability-engineer | runs-commands | aws, gcp, azure |
| finops-engineer | read-only | aws, gcp, azure |
| security-engineer | read-only | aws, gcp, azure |
| vulnerability-manager | read-only | aws, gcp, azure |
| web3-engineer | read-only | aws, gcp, azure |

## Adding a skill

1. `cp -R skills/_TEMPLATE skills/<name>` (then rename nothing — the folder name IS the skill name).
2. Edit `skills/<name>/SKILL.md`: frontmatter (`name` must equal the folder name, `description`, `safety-label`) + the body sections.
3. Add an entry to `index.json`.
4. `./scripts/validate.sh` then `./scripts/install.sh <name>`.

See [AGENTS.md](AGENTS.md) for the full authoring conventions.

## Roadmap

- [ ] DevSecOps depth: `secrets-manager`, `security-logging`, `cloud-security-posture`, `incident-responder`
- [ ] Populate `references/{aws,gcp,azure}.md` for the multi-cloud skills
- [ ] Add `adapters/codex/` and `adapters/opencode/`
- [ ] Publish as a Claude Code plugin

## References & acknowledgements

All skill content is original. The repo's design draws on prior art in the Agent Skills
ecosystem — credited here, not copied:

- **[cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)** — the evidence-first methodology in `security-engineer` (trust-boundary findings, impact-based severity, rejecting best-practice-checklist noise) is informed by Cloudflare's security-audit skill.
