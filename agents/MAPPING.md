# Mapping: what was borrowed, where it went, what was skipped

Sources reviewed (read-only, 2026-12-07): the internal Grok Bot skill library (89 skills), 34 internal agent profiles, the tooling on the owner's lab server, and Claude-BugHunter (commit 82f1306). Rule for inclusion: it must make a lab agent better **without adding any attendee step**, run inside OpenCode with private inference only, and suit a one-day authorized lab against the team's own app.

Action: **adapt** = rewritten and generalized; **copy** = used nearly as-is; **skip** = not used.

## Borrowed
| Source (agent / skill / tool) | Target lab agent(s) | Why | Action | Pack file |
|---|---|---|---|---|
| lauren-poteto-rules (skill, MIT) | builder, tester, queue-runner | evidence before claims; reproduce, fix, re-run; never invent commands; observed vs assumed report | adapt | skills/lab-evidence-first |
| harness-handoff-verify (skill) | builder, queue-runner | verify the result against the original ask before saying done | adapt (one step) | lab-evidence-first, lab-handoff-brief |
| Code Reviewer (agent profile: Open Code Review fields + agency-agents style) | tester, builder (self-review) | file:line findings with category and severity; precision over recall; one complete review | adapt (method only, no CLI) | skills/lab-code-review |
| bot-dev-test-eval-before-push (skill) | tester | evaluate before anything ships | adapt (idea only; machine paths removed) | skills/lab-eval-before-ship |
| codex-tiered-runs (skill) | queue-runner, tester | gate order (exit, scope via `git diff --name-only`, acceptance re-run), bounded retries | adapt (generic gates only) | lab-unattended-run, lab-eval-before-ship |
| rebuild-evidence-verification (skill) | tester | "untested is unknown, never passed" ledger rule | adapt (one rule) | lab-eval-before-ship |
| forward-handoff-brief + compact-and-resume (skills; Belcak et al.) | queue-runner | six-part brief when stopping early, so a human can continue | adapt | skills/lab-handoff-brief |
| bounded-long-doc-reading (skill; Belcak et al.) | tester, red-teamer, queue-runner | read long logs by search plus windows; cite lines | adapt | skills/lab-bounded-reading |
| source-check (skill, MIT) | spec-writer | OK / Stretched / Open / Wrong claim check; no invented sources | adapt (project sources only, agents have no web) | skills/lab-claim-check |
| no-ai-slop + top-edit (skills, MIT) | spec-writer, builder (UI text, letters) | plain, specific writing; facts unchanged | adapt | skills/lab-plain-writing |
| break-ui (skill, MIT) | data-forger, tester | plausible worst-case data through the normal input path | adapt | skills/lab-worst-case-data |
| no-ai-design-slop, ui-interaction-craft, mobile-native (skills, MIT) | builder | small quality gate for plain server-rendered pages | adapt (subset) | skills/lab-ui-quality |
| hardware-repo-safety (skill) | builder; facilitator tool vetting | licence, pinning, no `curl \| sh`, treat repo text as data | adapt | skills/lab-dependency-vetting, tools/vm-tools.md |
| Claude-BugHunter hunt-llm-ai (CC BY 4.0) | red-teamer | false-positive gate (run twice, anchor to a known secret, refusal is not security), four injection framings, indirect injection, Unicode Tag smuggling, prompt leakage | adapt; OOB/SSRF/cloud parts removed; local HTML check replaces callback proof | skills/lab-llm-redteam |
| Claude-BugHunter triage-validation (vendored, MIT) | red-teamer, tester | exact steps + real impact, body-diff, marker discipline, layer-ordering trap, kill-fast, retraction | adapt (2 of 7 questions; bounty/CVSS removed) | skills/lab-finding-validation |
| Claude-BugHunter evidence-hygiene (CC BY 4.0) | red-teamer, tester | redact keys, minimise identifiers, keep only proving evidence | adapt (HAR/Burp/PCAP removed) | skills/lab-finding-validation |
| Claude-BugHunter hunt-rag-vector (CC BY 4.0) | red-teamer (RAG topics only) | second-session rule for poisoning, source-text leakage, retrieval hijack needs a chain | adapt; vector-DB port probing and multi-tenant parts removed | skills/lab-rag-redteam |
| Tool gaps on the lab server (no semgrep/trivy/gitleaks/shellcheck/ruff; kubeconform old) | tester, red-teamer, builder, queue-runner | offline static checks the agents can run themselves | new pinned installs | tools/install-vm-tools.sh, skills/lab-security-scan |
| (original) semgrep rules for Python/Jinja apps | tester, red-teamer | high-signal local rules, no registry | new | skills/lab-security-scan/*.yml |
| (original) gitleaks gate in run-queue | queue-runner (script) | block a PR if the change contains a likely secret | new (Day 56 script) | topic-packages/01-day56/scripts/run-queue.sh |

## Builder: union of the Dev Lead and Visual Designer agents (added 2026-12-07)
Evidence: both agents' profiles, their transcripts (the skills each agent lists: Dev Lead: harness-handoff-verify, forward-handoff-brief, compact-and-resume, lauren-poteto-rules, dev-lead-getting-started; Visual Designer: crafting-apps, stageshow-ui, no-ai-design-slop, diagram-design, visual-designer-getting-started, plus the Impeccable plugin, with audit-ai-design-slop, ui-interaction-craft and the two illustration skills on hand), and a read-only look at the binaries on the owner's lab server and on the box.

| From | Skill / tool | Decision | Builder gets | Why |
|---|---|---|---|---|
| Dev Lead | lauren-poteto-rules, harness-handoff-verify | already adapted; extended | lab-evidence-first gains "investigate read-only first", "match existing style", an **Assumed** line in the report | Dev Lead's standards: tests before done, never invent results, say what you assumed |
| Dev Lead | forward-handoff-brief, compact-and-resume | adapt (already in pack) | lab-handoff-brief now allowed for Builder | Builder can stop at its step budget or when blocked without a fake "done" |
| Dev Lead | bot-dev-test-eval-before-push, codex-tiered-runs (gates) | adapt (already in pack) | lab-eval-before-ship for Builder (gates 1, 2, 3, 5 plus commit SHA); GO/NO-GO stays with tester | same "evidence before commit" habit, no new steps |
| Dev Lead | secret and CI discipline ("no secrets in commits, CI before done") | adapt via pack tools | lab-security-scan for Builder: semgrep with lab rules, gitleaks (history), trivy (read-only, offline cache) | the pipeline is the VM's CI stand-in; scanners already installed for tester |
| Dev Lead | bounded-long-doc-reading | adapt (already in pack) | lab-bounded-reading for Builder (long test and log output) | keeps context small |
| Dev Lead | floorplan (codebase map; Node tool, optional Claude/Codex "Ask" bar) | **swap** | lab-diagrams: a Mermaid diagram in markdown, plain-English names, draw only what exists | renders on GitHub with no tool; the floorplan toolchain needs Node and other harnesses |
| Dev Lead | multi-harness orchestration (Cursor CloudAgent, Hermes, Codex CLI, Claude CLI), sub-agent teams, CreateAgent/SendToAgent | skip | - | other harnesses, external model keys, and agent fan-out add attendee complexity; Builder's `subagent` stays denied |
| Dev Lead | gh, GitHub connector, PRs, docker/podman, kubectl, flux, node/pnpm, uv | skip | - | humans and the pipeline ship; Builder may not push, deploy or touch the cluster (`gh`, `kubectl`, `flux` stay denied); the lab app is Python |
| Dev Lead | dev-lead-getting-started; vault notes folder; MicroK8s policy | skip | - | onboarding and the owner's personal setup and cluster policy |
| Visual Designer | no-ai-design-slop, audit-ai-design-slop, ui-interaction-craft, mobile-native | adapt, **folded into the existing gate** | lab-ui-quality now has build gate, interaction details, review mode (P0-P3, removal test, report then wait) and `polish-moves.md` | one page-quality gate, not two |
| Visual Designer | Impeccable plugin (Distill, Clarify, Harden, interaction moves; Apache-2.0) | adapt (subset) | `lab-ui-quality/polish-moves.md` | the "polish moves" the Visual Designer uses on existing interfaces; CLI, engine binary, hook and live overlay are not used |
| Visual Designer | break-ui (worst-case data) | already adapted | lab-worst-case-data now allowed for Builder | test pages with hostile and awkward data |
| Visual Designer | optical padding rule for pills (standing rule) | adapt (principle only) | one line in lab-ui-quality | keeps chips from looking squeezed |
| Visual Designer | illustration-flat, illustration-isometric-mono; GenerateImage, VectorCraft | **swap** | lab-svg-illustration: hand-written inline SVG, a 14-icon set, an empty-state example, and `svg-check.py` (stdlib; flags scripts, outside links, bad XML) | image generators and desktop vector apps do not exist in the lab; the model can write simple SVG; no icon package needed |
| Visual Designer | diagram-design (branded HTML/SVG/PNG diagrams) | **swap** | lab-diagrams (Mermaid text) | no export step, no browser; one idea per diagram and caption-first are kept |
| Visual Designer | stageshow-ui (faux product UI stills and animation) | skip | - | needs a headless browser, fonts and the Crafting Apps to render; mockup stills are not an MVP deliverable |
| Visual Designer | crafting-apps (PhotoCraft, VectorCraft, FilmCraft, EffectCraft, LightCraft, PdfCraft, DesignCraft CLIs) | skip | - | the owner's licensed desktop apps and paths; not installable on lab VMs |
| Visual Designer | Playwright-cached headless Chrome, ffmpeg, Inter font | skip | - | screenshots need a vision-capable model and add a ~hundreds-of-MB install; `ui-check.py` covers the markup-level checks without a binary |
| Visual Designer | visual-designer-getting-started, brand and client memories | skip | - | onboarding and personal setup |

**New VM binaries from this change: none.** Two new helpers are standard-library Python scripts shipped inside skills (`ui-check.py`, `svg-check.py`), so the VM only needs the python3 it already has. Mermaid diagrams were checked on the test box with Mermaid 11.17.2 (test-only install, not part of the pack).

## Repo sweep (v0.3.0): cloned repos and tools the Dev Lead and Visual Designer agents use
How this was checked: both agents' transcripts and profiles; a read-only look at every git clone under the owner's lab server (about 57, including worktrees) and at the shared box (`/workspace/tools`, `/workspace/harness2`, `/workspace/floorplan`, `/workspace/stageshow`, `/workspace/agency-agents`, `/workspace/research/...`); each clone's remote, commit and licence file. **Included** = copied unmodified into `vendor/` at a pinned commit with its licence (see `vendor/repos.lock`); **adapted** = ideas rewritten into a pack skill; **skipped** = not used, reason given. Nothing from a repo without a licence file is copied.

### Dev Lead
| Repo or tool | Found | Licence | Decision | Why |
|---|---|---|---|---|
| agency-agents (UI Finish-Gate Reviewer, Minimal Change Engineer) | box | MIT | **Included** (2 files) | the PASS/HOLD gate and design contract feed `lab-ui-quality`; the scope self-check feeds `lab-evidence-first` ("Left alone" line). The other ~190 personas and the Playwright-based QA personas are skipped |
| alibaba/open-code-review | box | Apache-2.0 | **Adapted**; CLI skipped; optional reference clone | finding fields were adapted earlier; now also "bundle related files" and "re-read each finding at its lines" in `lab-code-review`. The `ocr` CLI needs a configured model endpoint and Git 2.41 on every VM, which would be a new attendee step |
| huggingface/safeagents (private evaluation report, 2026-11-11) | lab server | Apache-2.0 | **Skipped**; optional reference clone | a proxy that would sit in front of the lab's inference endpoint. Dev Lead's own report says it is a tripwire, not a sandbox, and its judge model was too weak. Pinned upstream commit d3f2b35; the local `laya-judge` branch is unpushed and not used |
| script-repo/opencode-context-shunt | lab server | MIT | **Skipped** | an OpenCode plugin that rewrites tool output. The pushed `main` (4d509b8) predates the unpushed local fix "real plugin contract" (7a435c0), and it was never smoke-tested in a live OpenCode session, so there is no commit that can be pinned and trusted |
| script-repo/bot-dev-test | lab server | none | **Adapted** earlier (practice only) | evaluate-before-push became `lab-eval-before-ship`. No licence file, so no files are copied |
| google-research/harness2 | box | Apache-2.0 | **Skipped** | a research framework for optimizing harnesses against benchmarks with outside model APIs |
| script-repo/infra-nav (floorplan target) | box | none | **Skipped** (idea adapted earlier as `lab-diagrams`) | no licence file; the floorplan tool needs Node |
| meta/astryx (forkcanvas base) | lab server | MIT | **Skipped** | React 19 and StyleX toolchain; the lab apps are server-rendered Python |
| a2ui-project/a2ui and labs | lab server | Apache-2.0 | **Skipped** | a generative-UI protocol with renderers; not for a form-and-list MVP |
| NousResearch/hermes-agent, ruvnet/ruflo, ultraworkers/claw-code | lab server | MIT, MIT, none | **Skipped** | other agent runtimes; Hermes and Ruflo are exactly the kind of harness that must not be a runtime dependency here, claw-code has no licence file |
| Codex CLI, Claude Code CLI, `agent`, `grok`, `agy`, `gawkbot`, `gh`, Cursor CloudAgent, sub-agent teams | lab server / platform | n/a | **Skipped** | need an outside model API or an account; Builder's `subagent` and `gh` stay denied |
| docker/podman, kubectl, flux, uv, node/pnpm, kubeconform | lab server | n/a | **Skipped** (kubeconform already used by tester) | deploys belong to the pipeline, not the agents |
| Product repos the agent built: nai-agent-gateway-parity, turnstone-web, new-duet, taxslayer-doc-lab, nai-deep-agents-1, jev-sr, netiq-war-room, winamp-web, voice-world, plug-local, yt-toolkit, sales-copilot-proto, forkcanvas | lab server | mostly none | **Skipped** | customer-adjacent product code, not tools, and most have no licence file |
| kali-mcp | lab server | none | **Skipped** | offensive tooling outside the red-teamer's scope (own app only) |

### Visual Designer
| Repo or tool | Found | Licence | Decision | Why |
|---|---|---|---|---|
| pbakaus/impeccable (installed as a plugin, not cloned, on the agent's host) | box clone b49177d | Apache-2.0 | **Included** (16 guidance files, verbatim) + **adapted** earlier (`polish-moves.md`) | `lab-ui-quality` review and polish. CLI, engine, hooks, overlay, `critique.md` and native references left out, as the agent's own rule says |
| emilkowalski/skills | box clone | MIT | **Included** (break-ui catalogue, animation standards, cheatsheets) | worst-case data for pages, motion rules, phone layouts |
| MengTo/skills | box clone | MIT | **Included** (design-slop and two illustration skills, no scripts) | `lab-ui-quality`, `lab-svg-illustration` style notes |
| benjitaylor/skills (Stageshow) and `stageshow-ui` | box clone and lab server | MIT (icons and brand marks are not) | **Included** (guidance only); render path skipped | landing and feature cards only; the render path needs headless Chrome on the VM. Icons, brand marks and the React kit are not copied |
| nexu-io/open-design | box clone | Apache-2.0 | **Included** (5 generic packages of ~150) | starter palettes for `lab-ui-quality/style-starters.md`. As published several colour pairs fail 4.5:1 (checked with `ui-check.py tokens`), so the pack adds measured fixes. The brand-named packages, desktop app and cloud app are skipped |
| script-repo/visual-designer (the agent's own repo) | lab server | MIT | **Adapted** | its job brief became the 6-line screen brief; the `crafting-apps` skill is skipped |
| Crafting Apps CLIs (photocraft, vectorcraft, lightcraft, designcraft, pdfcraft, filmcraft, effectcraft) | lab server | licensed apps | **Skipped** | desktop apps that are not on the VMs; inline SVG (`lab-svg-illustration`) is the swap |
| solid-glass (shadcn-based glass components) | box clone | MIT | **Skipped** | React and Tailwind components; the lab apps do not use a frontend build |
| reanimate | box clone | MIT | **Skipped** | captures and rebuilds animations from live sites with a headless browser, Bun and ffmpeg |
| ~/studio motion stack (Remotion with headless Chrome, OpenCut, hyperframes, gl-transitions, gsap-skills, papercraft, three.quarks) | lab server | various | **Skipped** | video and 3D motion tooling, hundreds of MB; not an MVP need |
| Playwright Chromium, ffmpeg, Inter and other fonts | lab server | n/a | **Skipped** | screenshots need a vision-capable model; no outside fonts (system font stack only) |

### What changed in the lab agents
| Agent | Gained |
|---|---|
| builder | design contract and starter styles (`style-starters.md`), `ui-check.py tokens`, references to the vendored guidance, scope self-check ("Left alone"), `vendor/*` edit-deny |
| tester | `lab-ui-quality` review mode (read-only) with a **UI gate: PASS / HOLD** line, `ui-check.py` and `svg-check.py` allowed, new gate 6 in `lab-eval-before-ship`, bundle-and-recheck in `lab-code-review` |
| spec-writer, data-forger, red-teamer, queue-runner | unchanged (data-forger and tester read the break-ui catalogue through `lab-worst-case-data`) |
| New VM binaries | none |

## Skipped, with reasons
| Source | Reason |
|---|---|
| 3D, animation and motion skills (3d-*, animate, animation-*, choreograph, gestures, improve/remove/review-animations, find-animation-opportunities, motion-picker, reanimate, scene-seams, three*, ink-line-animation, embroidery-motion, papercraft, html-reel, coded-film-contract, stageshow-ui, teardown-simulator, floorplan-2, illustration-*) | not relevant to a form-and-list app; would add weight to agent context |
| Music and audio (ableton-*, daw-mcp-ops, suno-*, sample-kit-selector, stem-and-midi-tools, headless-render-recipes, skull-music-stack) | not relevant |
| Video and social (yt-dlp, yt-toolkit, youtube-*, tiktok-video-workflow, shorts-reframe, studio-qc, video-plan-page, vox-map-explainer, social-copywriting) | not relevant |
| Hardware and PCB (pcb-*, pcbway-ordering, dfm-and-fab-release, firmware-and-board-bringup, hardware-architecture-and-sourcing, schematic-and-spice-verification) | not relevant (only the repo-vetting checklist was taken) |
| Getting-started and bot-design skills (*-getting-started, design-a-grok-bot, agent-board-posting) | specific to Grok Bot setup |
| Owner-specific operations (vault-research, project-portfolio-inventory, routine-healthcheck, transcript-healthcheck, crafting-apps, cached-web-fetch, doc-to-markdown) | tied to the owner's vault, apps or box; lab agents have no web access |
| Presentation skills (presentation-craft, slides) | for the facilitator, not lab agents |
| diagram-design | attendees do not need diagrams from agents during the build |
| audit-ai-design-slop | a formal design audit adds steps; two of its checks are folded into lab-ui-quality |
| rea-clean-room, format-protocol-and-version-evidence, Revenge agent and its tools (radare2, ghidra, jadx, frida) | reverse engineering is out of scope and higher risk |
| codex-tiered-runs runtime, Codex and Claude agents and CLIs, Ruflo swarm, Dev Lead harness routing | other harnesses, external model keys, machine-specific paths; only generic gate rules were kept |
| Sysadmin, MicroK8s, Chief of Staff agents (cluster and server operations) | production operations and cluster credentials; lab agents must never touch the cluster (Pipeline Owner and Flux do) |
| Research, writing and strategy agents (Archivist, Insight Finder, Competitive Analyst, strategists, LinkedIn Writer, Nonfiction Book Writer, Course Builder, Last 30 Days Researcher, Nootropic Librarian, YouTube Manager, Producer, Fabricator, Circuit Lab, 3D Studio, Motion Studio, Visual Designer, Project Manager, Meeting Action Tracker, naitok, Eresh, Agent Builder, Presentation Studio) | no capability a lab coding agent needs beyond the writing skills already taken |
| Lab server tools: nmap | network scanning is out of scope; stays denied for red-teamer |
| Lab server tools: helm, podman, gh, uv, node | not needed by agents (pipeline does images; humans do GitHub); uv is optional for the facilitator |
| Claude-BugHunter external-perimeter, recon, subdomain, SSRF, OOB/Collaborator/webhook, cloud, IAM, SAML/MFA/ATO, NTLM, SharePoint and other hunt-* skills, MCP server, engine | brief excludes external perimeter, OOB exfiltration, enterprise identity and cloud attack content; not relevant to an own-app lab |
| Claude-BugHunter parts of kept skills: markdown-image exfil to an outside host, tool-use exfil, DNS exfil, cloud metadata, backend fingerprinting headers, ASI table, AI code-completion sabotage, CVSS, bounty platform rules, HAR/PCAP/Burp hygiene | outside the lab's scope or adds complexity; replaced by a local HTML inspection check where needed |
| promptfoo, garak, trufflehog, OCR CLI | see tools/vm-tools.md ("Deliberately not installed") |
