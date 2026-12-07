# Topic package 01 - "Day 56": The Complaint Clock Keeper

Fictional, synthetic workshop app inspired by public FCAC complaint-handling expectations for Canadian banks
(Inspired by a large Canadian bank's complaint-handling obligations; nothing here is any bank's system or data).

Attendee instructions: `../../labs/lab-guide-01-day56.md`.

## What the TUI does with this folder  [FACILITATOR SETUP]
1. Copies it to the team VM as `~/work/day56-grpNN` (or clones the pre-seeded team repo there).
2. Runs `scripts/stage-personalize.sh grpNN <github_org> <nai_model> [metallb_pool] [seed_tag]`.
3. Points `origin` at `git@github.com:<github_org>/day56-grpNN.git`.

## Tokens replaced at staging
Double-underscore tokens (written as two underscores, the name, two underscores) are replaced by `scripts/stage-personalize.sh`: `GRP` (grp01..grp04), `GITHUB_ORG` (lowercased), `NAI_MODEL`, `METALLB_POOL`, `SEED_TAG`.

## Contents
| Path | What |
|---|---|
| AGENTS.md | project rules every OpenCode agent reads |
| opencode.jsonc | OpenCode V2 config: private provider + guard-rail permissions |
| .opencode/agents/ | spec-writer, data-forger, builder, tester, red-teamer, queue-runner |
| .opencode/skills/ | 9 skills (SKILL.md each) |
| .opencode/commands/ | /write-spec, /build-task, /run-evals, /pentest |
| compat/opencode-v1/ | same agents/config in OpenCode V1 format + scripts/use-opencode-v1.sh |
| app/, tests/, Dockerfile | Lab 0 hello app (stdlib) - replaced in Lab 2 |
| .github/workflows/build.yml | test -> build -> push to GHCR |
| deploy/base, deploy/overlays/{dev,qa,prod} | Kustomize: Deployment + MetalLB LoadBalancer Service |
| deploy/flux/ | reference copy of the Flux objects (they live in the fleet repo) |
| scripts/ | promote.sh, smoke.sh, run-queue.sh, stage-personalize.sh |
| data/sample-complaints.csv | 10 SYNTHETIC complaints |
| evals/, findings/, queue/, labs/, docs/ | Lab 4-6 materials |

## Checkpoint branches  [FACILITATOR SETUP]
`cp1-spec`, `cp2-mvp`, `cp3-dev`, `cp4-promoted`, `cp5-hardened`, `cp6-queue` - built by the facilitator from a
dry run of this package and pushed to each team repo before the day.
