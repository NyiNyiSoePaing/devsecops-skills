# devsecops-skills

My own collection of **18 specialized DevOps / DevSecOps agent skills** for AI coding tools
(Claude Code first; Codex / OpenCode adapters planned). Each skill is a focused specialist —
Kubernetes, Terraform, CI/CD, cloud (AWS/Azure/GCP), Cloudflare edge, databases, FinOps,
security, and web3 — authored for the stacks I actually run, with a `devsecops-router` that
dispatches a request to the right one.

Skills follow the **Agent Skills** convention: one folder per skill with a `SKILL.md`
(and optional `references/` for cloud-specific detail).

![validate](https://github.com/NyiNyiSoePaing/devsecops-skills/actions/workflows/validate.yml/badge.svg)

## Install

### One command (any tool)

```bash
./scripts/setup.sh
```

An interactive menu: pick your tool (Claude Code / Codex / OpenCode / Gemini CLI / Copilot),
and it **installs, updates, or uninstalls** — detecting what's already set up.

### Or do it manually

**Claude Code** (single-plugin marketplace — installs all 18 skills):
```bash
claude plugin marketplace add NyiNyiSoePaing/devsecops-skills
claude plugin install devsecops-skills@devsecops-skills
```
To update, re-run `./scripts/setup.sh` → Claude Code → Update (clean remove → re-add → install,
since older Claude Code has no `plugin update`), then restart the session.

**Codex** (native skills — Codex reads the *same* `SKILL.md` format, lazy-loaded). Use Codex's
built-in **skill-installer** to pull from GitHub — pass the repo, ref, and skill path:

```bash
# one skill, globally (into ~/.codex/skills/)
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo NyiNyiSoePaing/devsecops-skills --ref main --path skills/kubernetes-engineer

# several skills in one call (the installer accepts multiple --path)
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo NyiNyiSoePaing/devsecops-skills --ref main \
  --path skills/devsecops-router --path skills/kubernetes-engineer --path skills/terraform-engineer

# into a project-local skills dir instead of global, with --dest
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo NyiNyiSoePaing/devsecops-skills --ref main --path skills/aws-cloud-engineer \
  --dest /path/to/project/.agents/skills
```

For all 18 at once, `./scripts/setup.sh` → Codex copies them into `~/.codex/skills/`. Either way
they're lazy-loaded like the Claude plugin — no heavy always-on file.

**OpenCode / Gemini CLI / Copilot** (anything that reads `AGENTS.md`):
```bash
cp dist/AGENTS.md /path/to/your/project/AGENTS.md    # project-scoped (full, ~15k tok)
cp dist/AGENTS.lite.md ~/.<tool>/AGENTS.md           # global (router + catalog, ~1.7k tok)
```
Regenerate `dist/` with `./scripts/build.sh` if you edit skills.

Validate the repo anytime with `./scripts/validate.sh` (and `claude plugin validate .`).

## How it works

Each skill is a focused specialist with a trigger-rich `description` (so Claude selects it for
the right task) and a `safety-label` (`read-only` / `runs-commands` / `writes-files`). Every
skill follows the same discipline: **gather real evidence first, name the root cause, state
the blast radius, and confirm before anything destructive or outward-facing.** For ambiguous
or cross-domain requests, start with **`devsecops-router`** — it reads the task and routes to
the right specialist (plus reviewers for cross-cutting work).

## Use with other AI tools

**Claude Code** and **Codex** load the `skills/<name>/SKILL.md` folders **natively** (lazy-loaded).
For tools that only read `AGENTS.md`, `./scripts/build.sh` projects the skills into `dist/`:

| Artifact | For | How to use |
|---|---|---|
| `dist/AGENTS.md` | **project-scoped** — OpenCode, Gemini CLI, Copilot | Drop it in an infra project's root; full specialists (~15k tok, loaded only there) |
| `dist/AGENTS.lite.md` | **global/always-on** — e.g. a tool's `~/.<tool>/AGENTS.md` | Router + one-line catalog only (~1.7k tok); cheap to keep loaded everywhere |

**Full vs lite:** use the full bundle **project-scoped** (deep method, only where you do infra
work) and the lite bundle **globally** (the router + catalog knows what's available everywhere,
without paying for all 18 bodies every session). Re-run `./scripts/build.sh` after any skill
change — CI fails if `dist/` is stale.

## Layout

```
devsecops-skills/
├── skills/                        # one folder per skill (source of truth) — 18 skills, all loaded
│   ├── finops-engineer/
│   │   ├── SKILL.md               # the skill definition
│   │   └── references/            # (optional) cloud-specific detail: aws.md, gcp.md, azure.md
│   ├── kubernetes-engineer/SKILL.md
│   └── ... (18 skills)
├── template/SKILL.md              # copy this to author a new skill (kept OUT of skills/ so it isn't loaded)
├── index.json                     # machine-readable export of all skills (for adapters)
├── dist/                          # generated: AGENTS.md + AGENTS.lite.md (via build.sh)
├── scripts/
│   ├── setup.sh                   # interactive install / update / uninstall for any tool
│   ├── build.sh                   # skills/ → dist/ artifacts for other tools
│   └── validate.sh                # validate skill folders
├── .claude-plugin/
│   ├── plugin.json                # plugin manifest
│   └── marketplace.json           # single-plugin marketplace manifest
├── AGENTS.md                      # authoring rules + conventions
├── LICENSE
└── README.md
```

## Skills (18)

**Orchestration**
| Skill | Safety | What it owns |
|---|---|---|
| `devsecops-router` | read-only | Routes a request to the right specialist (+ reviewers) |

**Workloads, IaC & containers**
| Skill | Safety | What it owns |
|---|---|---|
| `kubernetes-engineer` | runs-commands | K8s workloads, manifests, live debugging (EKS/GKE/AKS/k3s) |
| `terraform-engineer` | runs-commands | Terraform/OpenTofu/Terragrunt, plan review, state |
| `docker-engineer` | writes-files | Dockerfiles, Compose, image size/hardening |
| `helm-engineer` | runs-commands | Helm charts, values, rendered-manifest validation |
| `argocd-gitops-engineer` | runs-commands | Argo CD / GitOps, sync health, drift |

**CI/CD**
| Skill | Safety | What it owns |
|---|---|---|
| `github-actions-engineer` | writes-files | GitHub Actions, OIDC, permissions hardening |
| `gitlab-ci-engineer` | writes-files | GitLab CI/CD pipelines, runners |

**Cloud & edge**
| Skill | Safety | What it owns |
|---|---|---|
| `aws-cloud-engineer` | runs-commands | AWS IAM/VPC/EKS/RDS, CloudTrail/CloudWatch |
| `azure-cloud-engineer` | runs-commands | Azure AKS/ACR/Entra ID/NSG/Key Vault |
| `gcp-cloud-engineer` | runs-commands | GCP GKE/IAM/Workload Identity/VPC/Cloud SQL |
| `cloudflare-edge-engineer` | writes-files | DNS/WAF/rate-limits/TLS/Workers, edge 5xx/429 |

**Data & observability**
| Skill | Safety | What it owns |
|---|---|---|
| `database-reliability-engineer` | runs-commands | Postgres/MySQL/Mongo/Redis, migrations, backups |
| `observability-engineer` | writes-files | Prometheus/Grafana, alerts, SLOs, tracing |

**Cost, security & web3**
| Skill | Safety | What it owns |
|---|---|---|
| `finops-engineer` | read-only | Cloud cost analysis, right-sizing, commitments |
| `security-engineer` | read-only | Evidence-first security review, trust boundaries |
| `vulnerability-manager` | read-only | CVE triage (KEV/EPSS/reachability), SBOM/VEX |
| `web3-engineer` | read-only | Smart-contract security, deploy safety, node ops |

## Adding a skill

1. `cp -R template skills/<name>` (the folder name IS the skill name).
2. Edit `skills/<name>/SKILL.md`: frontmatter (`name` must equal the folder name, `description`, `safety-label`) + the body sections.
3. Add an entry to `index.json`.
4. `./scripts/validate.sh`, then `./scripts/build.sh` to refresh `dist/`, then `./scripts/setup.sh` to (re)install.

See [AGENTS.md](AGENTS.md) for the full authoring conventions.

## Roadmap

**Shipped**
- [x] 18 skills across orchestration, workloads/IaC, CI/CD, cloud (AWS/Azure/GCP + Cloudflare), data, observability, cost, security, web3
- [x] `devsecops-router` dispatcher + `index.json` + Claude Code plugin & marketplace manifests
- [x] `setup.sh` (install/update/uninstall) / `build.sh` / `validate.sh` tooling + GitHub Actions CI
- [x] Installable as a Claude Code plugin (`claude plugin marketplace add NyiNyiSoePaing/devsecops-skills`)
- [x] Native skills in **Claude Code** (plugin) + **Codex** (`~/.codex/skills/`); `AGENTS.md` artifacts for OpenCode / Gemini CLI / Copilot

**Next**
- [ ] DevSecOps depth skills: `secrets-manager`, `security-logging`, `cloud-security-posture`, `incident-responder`
- [ ] Populate `references/{aws,gcp,azure}.md` for the multi-cloud skills (terraform, kubernetes, finops)
- [ ] Submit to Anthropic's official plugin directory (optional — self-hosted marketplace already works)

**Maybe later**
- [ ] `_test/` eval fixtures (trigger-selection + good/bad examples per skill)
- [ ] A stable rule-ID registry for consistent finding references

## References & acknowledgements

All skill content is original. The repo's design draws on prior art in the Agent Skills
ecosystem — credited here, not copied:

- **[cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)** — the evidence-first methodology in `security-engineer` (trust-boundary findings, impact-based severity, rejecting best-practice-checklist noise) is informed by Cloudflare's security-audit skill.
