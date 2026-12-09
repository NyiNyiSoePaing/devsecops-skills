# devsecops-skills

20 DevSecOps + full-stack agent skills for **Claude Code** & **Codex** — Kubernetes, Terraform,
CI/CD, cloud (AWS/Azure/GCP), Cloudflare, databases, FinOps, security, web3, and backend/frontend
dev — with a `devsecops-router` that dispatches to the right one. Each skill is a
`skills/<name>/SKILL.md` folder (Agent Skills format).

![validate](https://github.com/NyiNyiSoePaing/devsecops-skills/actions/workflows/validate.yml/badge.svg)

## Install

One interactive command (install / update / uninstall, any tool):

```bash
./scripts/setup.sh
```

Or manually:

**Claude Code**
```bash
claude plugin marketplace add NyiNyiSoePaing/devsecops-skills
claude plugin install devsecops-skills@devsecops-skills
```

**Codex** — native, via its skill-installer. `--path` takes one or more skill paths
(`--dest DIR` for project-local instead of global):
```bash
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo NyiNyiSoePaing/devsecops-skills --ref main \
  --path skills/devsecops-router skills/kubernetes-engineer skills/terraform-engineer
```
For all 18 at once: `./scripts/setup.sh` → Codex.

**OpenCode / Gemini CLI / Copilot** — anything that reads `AGENTS.md` (generate with `./scripts/build.sh`):
```bash
cp dist/AGENTS.md your-project/AGENTS.md      # project-scoped, full (~15k tok)
cp dist/AGENTS.lite.md ~/.<tool>/AGENTS.md    # global, router + catalog (~1.7k tok)
```

Claude Code & Codex lazy-load the skills natively; the `dist/AGENTS*.md` bundles are only for
tools without a native skills loader.

## Skills (20)

Grouped by domain (`group` field in `index.json`):

**router**
| Skill | Safety | Owns |
|---|---|---|
| `devsecops-router` | read-only | Routes a request to the right specialist |

**infrastructure**
| Skill | Safety | Owns |
|---|---|---|
| `kubernetes-engineer` | runs-commands | K8s workloads/manifests, live debugging (EKS/GKE/AKS/k3s) |
| `terraform-engineer` | runs-commands | Terraform/OpenTofu/Terragrunt, plan review, state |
| `docker-engineer` | writes-files | Dockerfiles, Compose, image size/hardening |
| `helm-engineer` | runs-commands | Helm charts, values, rendered-manifest validation |
| `argocd-gitops-engineer` | runs-commands | Argo CD / GitOps, sync health, drift |

**ci-cd**
| Skill | Safety | Owns |
|---|---|---|
| `github-actions-engineer` | writes-files | GitHub Actions, OIDC, permissions hardening |
| `gitlab-ci-engineer` | writes-files | GitLab CI/CD pipelines, runners |

**cloud**
| Skill | Safety | Owns |
|---|---|---|
| `aws-cloud-engineer` | runs-commands | AWS IAM/VPC/EKS/RDS, CloudTrail/CloudWatch |
| `azure-cloud-engineer` | runs-commands | Azure AKS/ACR/Entra ID/NSG/Key Vault |
| `gcp-cloud-engineer` | runs-commands | GCP GKE/IAM/Workload Identity/VPC/Cloud SQL |
| `cloudflare-edge-engineer` | writes-files | DNS/WAF/rate-limits/TLS/Workers, edge 5xx/429 |

**data**
| Skill | Safety | Owns |
|---|---|---|
| `database-reliability-engineer` | runs-commands | Postgres/MySQL/Mongo/Redis, migrations, backups |
| `observability-engineer` | writes-files | Prometheus/Grafana, alerts, SLOs, tracing |

**cost**
| Skill | Safety | Owns |
|---|---|---|
| `finops-engineer` | read-only | Cloud cost analysis, right-sizing, commitments |

**security**
| Skill | Safety | Owns |
|---|---|---|
| `security-engineer` | read-only | Evidence-first security review, trust boundaries |
| `vulnerability-manager` | read-only | CVE triage (KEV/EPSS/reachability), SBOM/VEX |

**developer**
| Skill | Safety | Owns |
|---|---|---|
| `backend-engineer` | writes-files | REST/GraphQL APIs, service code, auth, ORM, jobs |
| `frontend-engineer` | writes-files | React/Vue/Svelte components, state, a11y, perf |

**web3**
| Skill | Safety | Owns |
|---|---|---|
| `web3-engineer` | read-only | Smart-contract security, deploy safety, node ops |

Every skill gathers evidence first, names the root cause, states the blast radius, and
confirms before anything destructive. Start with `devsecops-router` when unsure.

## Add a skill

`cp -R template skills/<name>` → edit its `SKILL.md` (folder name = `name`) → add to
`index.json` → `./scripts/validate.sh && ./scripts/build.sh`. See [CONTRIBUTING.md](CONTRIBUTING.md).

---

Original work, MIT. The `security-engineer` methodology is informed by
[cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill).
