# Agentic Software Engineering Workshop 2026

All-day, hands-on workshop: **spec in, proof out**. Teams of four use **OpenCode** agents against a **private inference endpoint** to turn a problem into a spec, an MVP, a pipeline (**GitHub Actions -> GHCR -> Flux on NKP**), a promotion path (Dev -> QA -> Prod), evals plus a security pass, and finally an unattended agent queue.

> All data in this repository is **synthetic or public**; never paste real customer, citizen or employee data into anything during the day. The repository contains no secrets: the inference endpoint and key live in a protected file on each team VM, outside the repo.

## Attendees: you only need a browser
Your team VM is **already set up** by the facilitator: all packages and tools, this repo, your working folder, and OpenCode with the lab inference endpoint and key. You do not clone, install, or configure anything.

1. Log in to your **VDI desktop** and open a **web browser**.
2. Open **OpenCode**: `http://<team-vm>:<port>/` (your facilitator tells you the VM name and port, for example the team VM `APP-GRP-01` on port `4096`). Sign in with user `opencode` and password `opencode` (the lab default), unless your facilitator gave you a different password.
3. Work in your team folder (OpenCode is already opened in it, for example `grp01-day56`). Describe what you want; the agents and skills are already installed.
4. **Optional, VS Code in the browser**, same VM: `http://<team-vm>:<port>/` (your facilitator gives the port, for example `8080`). Use it to browse the filesystem, read or edit files, and open a terminal. The **OpenCode extension** is pre-installed (instead of GitHub Copilot): press `Ctrl+Esc`, or use the OpenCode button at the top right of an editor, to open OpenCode in a terminal beside your code. It connects to the same OpenCode server with no setup. Edits show up in OpenCode and the other way round. **Claude Code** is installed too: type `claude` in any terminal, or open the Claude Code panel in VS Code. It is already pointed at the lab gateway and needs no Anthropic sign-in (details and limits in [`vm-seed/README.md`](vm-seed/README.md#claude-code-cli--vs-code-extension)).

Follow the lab guide in `labs/` (**Lab 0 -> Lab 6**). Where the guide's Step 0.3 says to clone the repo, **skip it**: it is already on your VM. If you fall behind, the facilitator will point you at a catch-up checkpoint (`scripts/catch-up.sh cpN-...` in your working folder, run from the VS Code terminal).

Something not loading, or the model does not answer? Tell a facilitator; they have a one-command check (`vm-seed/verify-vm.sh`).

## Facilitators: one command per team VM
On each Linux team VM, as the lab user (a normal account; `sudo` without a password prompt is only needed for the scanners):
```bash
curl -fsSL https://raw.githubusercontent.com/script-repo/ntnx-agentic-swe-workshop-2026/main/bootstrap.sh | bash
```
It clones this repo to `~/ntnx-agentic-swe-workshop-2026`, installs pinned **OpenCode 2.4.5**, **code-server** with the OpenCode VS Code extension, and **Claude Code 2.1.337** (CLI plus VS Code extension) (checksum-verified, user-level), writes the endpoint settings (mode 0600, outside the repo), stages the team workspace, starts both web services and prints the two URLs. Safe to re-run. OpenCode 2.x signs in as user `opencode` / password `opencode` (lab default) unless you set `WORKSHOP_OC_PASSWORD`. A re-run with no password flag keeps a password already on the VM.

**`NAI_BASE_URL`, `NAI_API_KEY` and `NAI_MODEL` are required for a working deploy.** Put them on the `bash` side of the pipe (the key never goes into the URL):
```bash
curl -fsSL https://raw.githubusercontent.com/script-repo/ntnx-agentic-swe-workshop-2026/main/bootstrap.sh \
  | NAI_BASE_URL=https://<nai-host>/enterpriseai/gateway/v1 NAI_API_KEY=<team-key> NAI_MODEL=<model> bash -s -- --team grp01 --topics 01 --oc-port 4096 --cs-port 8080
```
`NAI_MODEL` is the unified endpoint name (for example `db-uep-1`), not the underlying model id. Add `NAI_INSECURE_TLS=1` on that same `bash` side when the gateway certificate is self-signed or does not match the host. To keep the key out of shell history, put the `NAI_*=` lines in a mode-0600 file and add `--secrets-file /path/file`. Without the three values the seed still finishes, but it writes `CHANGE_ME_*` placeholders and warns loudly; OpenCode will not reach a real model until you set them. To point a reused VM at a new endpoint or rotate the key without reseeding:
```bash
NAI_BASE_URL=https://<nai-host>/enterpriseai/gateway/v1 NAI_API_KEY=<team-key> NAI_MODEL=<model> vm-seed/configure-endpoint.sh
# same command: vm-seed/services.sh endpoint
```
On a terminal with no values, `configure-endpoint.sh` prompts (the API key is hidden), then rewrites `~/.config/workshop/endpoint.env` (mode 0600) and restarts OpenCode. **Claude Code** talks to the same Nutanix gateway natively (Anthropic Messages API, no translator), following the official guide [Configure Claude Code to use Nutanix Agent Gateway](https://www.nutanix.dev/2026/11/05/configure-anthropic-claude-code-to-use-nutanix-agent-gateway/). It needs an extra value only if your Messages endpoint differs from the chat endpoint: `NAI_CLAUDE_MODEL` (default `NAI_MODEL`); optional `NAI_ANTHROPIC_BASE_URL` and `NAI_CLAUDE_API_KEY`. The seed points Claude Code's picker at that endpoint name, caps output at 8192 tokens (`NAI_MAX_OUTPUT_TOKENS`) and context at 131072 (`NAI_CONTEXT_TOKENS`), and opens Claude from the editor button in a terminal. Staging also copies the lab agents and skills into `.claude/` for Claude Code. The NAI side must provide a **Messages** unified endpoint (see `vm-seed/README.md`). Skip it with `--no-claude`. Options, ports, services, the sudo step and the login notes: [`vm-seed/README.md`](vm-seed/README.md). Check a VM any time: `vm-seed/verify-vm.sh [--endpoint]`.

`start.sh` (topic picker) is a facilitator/advanced tool: it re-stages a topic for a team on a VM that is already seeded (`./start.sh --help`). Seeding uses it for you.

For NKP with a non-default MetalLB pool and Flux namespace, add `--metallb-pool metallb --flux-namespace kommander-flux` (verify the actual namespace first). Staging does not register or deploy Flux objects, create cluster privileges, or push code. A facilitator must configure those separately; scope Flux reconciliation credentials to that team's namespaces.

## Topics
| # | Topic | Status |
|---|---|---|
| 01 | `topics/01-day56` - Day 56: The Complaint Clock Keeper | **READY** |
| 02 | `topics/02-right-of-way` - Right-of-Way, Right Now: Vegetation Triage | **READY** |
| 03 | `topics/03-one-city-many-voices` - One City, Many Voices: The Resident Request Router | **READY** |
| 04 | `topics/04-ask-the-archive` - Ask the Archive: The Cited Knowledge Desk | **READY** |
| 05 | `topics/05-one-voice-many-hands` - One Voice, Many Hands: The Chief of Staff | **READY** |
| 06 | `topics/06-byo` - Your Problem, Our Pattern (bring your own) | **READY** (uses `starter-kits/original-problem-template`) |

All six topics now contain a Lab 0 starter. Topics 2–6 include scenario-specific checkpoint code, prompts and tests. The optional Lab 7 packages are separate from the baseline live validation. Stage all six with `--topics all`; publish only the chosen topic to the team repository. Never force-push a different topic onto an active team repository.

## Repository layout
```
README.md               this file
bootstrap.sh            facilitator one-liner: clone + seed a team VM (calls vm-seed/seed-vm.sh)
vm-seed/                VM seeding: seed-vm.sh, configure-endpoint.sh, install-opencode.sh, install-code-server.sh, install-claude.sh, services.sh, verify-vm.sh
start.sh                topic picker / stager (facilitator/advanced; seeding calls it)
.env.example            placeholders for the inference endpoint (NAI_BASE_URL, NAI_API_KEY, NAI_MODEL); real values never go in the repo
agents/                 lab agent pack v0.3.0: 6 agents (V2 + V1 compat), 17 lab-* skills, vendor/ reference copies, tools/, LICENSES/
topics/                 01-day56 and 02..06 (built starters); each has TOPIC.txt (title, status) read by start.sh
labs/                   lab guide for topic 01 (Markdown + PDF) and its source
starter-kits/           six generic kits + original-problem template
facilitator/            design, run-of-show, agenda, use-case write-ups, deck (PDF + PPTX)
NOTICE.md               third-party licence summary (full texts in agents/LICENSES/ and next to each vendored copy)
```

## Vendored reference material (decision)
`agents/vendor/` (about 700 KB: design guidance, starter palettes, review personas from six upstream repos) is **committed** rather than fetched, because it is small, it must work offline on the VMs, and every file is pinned by `agents/vendor/repos.lock` and checksummed in `agents/vendor/MANIFEST.sha256`. Each copy keeps its upstream licence and a `SOURCE.md`. Verify any time: `python3 agents/tools/vendor.py verify` (offline). Facilitators can re-fetch and compare with `agents/tools/fetch-vendor.sh refresh`.

## Safety rules (every team, every topic)
Synthetic or public data only. A human approves anything consequential. Agents never run `git push`, `kubectl`, `flux` or `gh`; humans ship. Security testing targets **only your own team's app / QA namespace** after the facilitator confirms scope. No secrets in Git: the endpoint key lives in a 0600 file on the VM, outside the repo.
