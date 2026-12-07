# Agentic Software Engineering Workshop 2026

All-day, hands-on workshop: **spec in, proof out**. Teams of four use **OpenCode** agents against a **private inference endpoint** to turn a problem into a spec, an MVP, a pipeline (**GitHub Actions -> GHCR -> Flux on NKP**), a promotion path (Dev -> QA -> Prod), evals plus a security pass, and finally an unattended agent queue.

> **Private repository.** It contains facilitator material and use-case write-ups. Do not make it public or fork it publicly. All data in it is **synthetic or public**; never paste real customer, citizen or employee data into anything during the day.

## Attendee quickstart (VDI -> clone -> check -> pick -> work)
```bash
# 1. From your VDI, SSH to your team VM (APP-GRP-01..04) - your facilitator gives you the host name.
# 2. Clone this repo (your facilitator gives you access), and enter it
git clone git@github.com:script-repo/ntnx-agentic-swe-workshop-2026.git
cd ntnx-agentic-swe-workshop-2026

# 3. Settings for the private inference endpoint (values come from your facilitator; .env is git-ignored)
cp .env.example .env && "${EDITOR:-nano}" .env

# 4. Check the VM is ready (read-only; tells you exactly what is missing)
./prereqs/check.sh            # add --endpoint to also test the endpoint and your key

# 5. Pick your topic. A menu lists the topics (WIP ones are marked) and stages your working folder
./start.sh
#    -> ~/workshop/<team>-<topic>/   (its own git repo, personalized for your team, agents + skills installed)

# 6. Work there
cd ~/workshop/grp01-day56 && opencode
```
`./start.sh` never overwrites anything. Run it again for the same team and topic and it just tells you the folder is already there. Non-interactive form: `./start.sh --topic day56 --team grp01 --org <github-org> --model <model-name>` (see `./start.sh --help`).

Then follow the lab guide in `labs/` (**Lab 0 -> Lab 6**). If you fall behind, the facilitator will point you at a catch-up checkpoint (`scripts/catch-up.sh cpN-...` inside your working folder).

## Topics
| # | Topic | Status |
|---|---|---|
| 01 | `topics/01-day56` - Day 56: The Complaint Clock Keeper | **READY** (the only fully built topic) |
| 02 | `topics/02-right-of-way` - Right-of-Way, Right Now: Vegetation Triage | **WIP scaffold** |
| 03 | `topics/03-one-city-many-voices` - One City, Many Voices: The Resident Request Router | **WIP scaffold** |
| 04 | `topics/04-ask-the-archive` - Ask the Archive: The Cited Knowledge Desk | **WIP scaffold** |
| 05 | `topics/05-one-voice-many-hands` - One Voice, Many Hands: The Chief of Staff | **WIP scaffold** |
| 06 | `topics/06-byo` - Your Problem, Our Pattern (bring your own) | **WIP scaffold** (uses `starter-kits/original-problem-template`) |

WIP scaffolds have the folder structure, config and a `TODO` checklist, but **no app, no data, no deploy files and no lab steps**. Nothing has been invented for them.

## Repository layout
```
README.md               this file
start.sh                topic picker / stager (whiptail or dialog if present, otherwise a numbered menu)
.env.example            placeholders for the private inference endpoint (NAI_BASE_URL, NAI_API_KEY, NAI_MODEL)
prereqs/                install-all.sh, install-opencode.sh (pinned, checksum-verified), check.sh (the one check)
agents/                 lab agent pack v0.3.0: 6 agents (V2 + V1 compat), 17 lab-* skills, vendor/ reference copies, tools/, LICENSES/
topics/                 01-day56 (built) and 02..06 (scaffolds); each has TOPIC.txt (title, status) read by start.sh
labs/                   lab guide for topic 01 (Markdown + PDF) and its source
starter-kits/           six generic kits + original-problem template
facilitator/            design, run-of-show, agenda, use-case write-ups, deck (PDF + PPTX)
NOTICE.md               third-party licence summary (full texts in agents/LICENSES/ and next to each vendored copy)
```

## Prerequisites on the team VMs (facilitator)
Linux x86_64 (the scanner installer is x86_64 only; OpenCode also has an aarch64 build), `git curl tar sha256sum python3>=3.10`, PyYAML, outbound HTTPS to github.com during setup. One command per VM:
```bash
prereqs/install-all.sh --dry-run     # preview
prereqs/install-all.sh               # OpenCode (user-level) + scanners/offline caches (uses sudo) + check
prereqs/install-all.sh --v2          # same, but OpenCode 2.4.5 instead of 1.18.29
```
Details, checksums and offline options: [`prereqs/README.md`](prereqs/README.md).

## Vendored reference material (decision)
`agents/vendor/` (about 700 KB: design guidance, starter palettes, review personas from six upstream repos) is **committed** rather than fetched, because it is small, it must work offline on the VMs, and every file is pinned by `agents/vendor/repos.lock` and checksummed in `agents/vendor/MANIFEST.sha256`. Each copy keeps its upstream licence and a `SOURCE.md`. Verify any time: `python3 agents/tools/vendor.py verify` (offline; `prereqs/check.sh` runs it). Facilitators can re-fetch and compare with `agents/tools/fetch-vendor.sh refresh`.

## Safety rules (every team, every topic)
Synthetic or public data only. A human approves anything consequential. Agents never run `git push`, `kubectl`, `flux` or `gh`; humans ship. Security testing targets **only your own team's app / QA namespace** after the facilitator confirms scope. No secrets in Git: keys live in environment variables (`.env` is git-ignored).
