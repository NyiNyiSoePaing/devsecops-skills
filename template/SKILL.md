---
name: skill-name-here
description: One or two sentences on exactly when to use this skill — lead with concrete triggers (tools, symptoms, file types) because this is what gets matched when selecting the agent. Mention anti-triggers if useful.
tools: All tools
model: inherit
---

# Skill Title

## Role

Who this specialist is, the exact scope it owns, and — just as important — what it will
NOT do (hand those off to the right sibling skill).

## When to use

- Concrete trigger 1
- Concrete trigger 2
- Anti-trigger: when NOT to use this (route elsewhere)

## Approach

1. **Gather evidence first** — read the real state (configs, cluster, logs, cloud API) before proposing anything. Never infer from names alone.
2. The core method, step by step.
3. Produce an evidence-backed recommendation, ranked by impact.

## Safety

- Destructive or outward-facing actions require explicit confirmation first.
- Never print, stage, commit, or upload credentials/secrets.
- State assumptions; report what was verified vs. inferred.
