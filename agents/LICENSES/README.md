# Licences and attribution

The pack's skills are rewritten, shortened adaptations. Where a skill adapts third-party material, its `Source:` footer names the origin and the changes made. Upstream licence texts are kept here as their licences require.

| Upstream | Licence | Used in | File |
|---|---|---|---|
| Claude-BugHunter by Sachin Sharma, github.com/elementalsouls/Claude-BugHunter, commit 82f130667e74cbe6cb41430df3c3e3f5fbc75628 (2026-12-06 23:31 ET) | Skill/document content: CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Code: MIT | lab-llm-redteam (from hunt-llm-ai), lab-rag-redteam (from hunt-rag-vector), lab-finding-validation (evidence part, from evidence-hygiene) | Claude-BugHunter-LICENSE-CONTENT-CC-BY-4.0.txt, Claude-BugHunter-LICENSE-MIT.txt, Claude-BugHunter-NOTICE.txt |
| shuvonsec/claude-bug-bounty (vendored in Claude-BugHunter as triage-validation) | MIT, Copyright (c) 2026 Claude Bug Bounty Hunter Contributors | lab-finding-validation (validation part) | MIT-shuvonsec-claude-bug-bounty.txt |
| unicodef1wn/lauren-poteto-rules, commit a6f818e1 | MIT, Copyright (c) 2026 unicodef1wn | lab-evidence-first | MIT-lauren-poteto-rules.txt |
| coolxeo/grok-bot-skills (source-check, no-ai-slop, top-edit), commit be301de2 | MIT, Copyright (c) 2026 coolxeo | lab-claim-check, lab-plain-writing | MIT-coolxeo-grok-bot-skills.txt |
| nadiem99/claude-writing-skills (credited upstream of source-check) | MIT, Copyright (c) 2026 Nadiem Mahmoud | lab-claim-check (indirect) | MIT-nadiem99-claude-writing-skills.txt |
| Emil Kowalski skills (break-ui, ui-interaction-craft, mobile-native), commit 64eb3deb | MIT, Copyright (c) 2026 Emil Kowalski | lab-worst-case-data, lab-ui-quality | MIT-emilkowalski-skills.txt |
| MengTo/skills (no-ai-design-slop, audit-ai-design-slop, illustration-flat, illustration-isometric-mono), commit 3cc93458 | MIT, Copyright (c) 2026 Meng To | lab-ui-quality, lab-svg-illustration (style principles only) | MIT-MengTo-skills.txt |
| Impeccable by Paul Bakaus, github.com/pbakaus/impeccable, commit b49177d (engine 0.1.27); itself started from Anthropic's frontend-design skill | Apache License 2.0 | lab-ui-quality/polish-moves.md (Distill, Clarify, Harden, adapted) | Apache-2.0-impeccable-LICENSE.txt |
| haydenschmitty/floorplan v0.6.0 (via the internal floorplan skill) | MIT, Copyright (c) 2026 Hayden Smith | lab-diagrams (idea only: plain-English names, draw what exists) | MIT-haydenschmitty-floorplan.txt |

**Vendored copies (v0.3.0)** are unmodified and sit in `vendor/<name>/` with their own licence file and `SOURCE.md`:

| Upstream | Licence | Folder | Licence file here |
|---|---|---|---|
| Impeccable (16 guidance files), commit b49177d32788f2dc585c42831d845dacf1ebed2c | Apache-2.0 | `vendor/impeccable` | Apache-2.0-impeccable-LICENSE.txt |
| Emil Kowalski skills (break-ui, review-animations, animation-performance, mobile-native, cheatsheets), commit 64eb3deb9a5fbfa041faf783e0bc3fd635872e9c | MIT, Copyright (c) 2026 Emil Kowalski | `vendor/emilkowalski-skills` | MIT-emilkowalski-skills.txt |
| MengTo/skills (guidance only, no scripts), commit 3cc93458c4949c39a04e938ea7892a1d6d3d40bf | MIT, Copyright (c) 2026 Meng To | `vendor/mengto-skills` | MIT-MengTo-skills.txt |
| Stageshow by Benji Taylor (guidance only), benjitaylor/skills commit 802057409787133703c56001080169e347305572 | MIT. The app icons and brand marks in that repository are **not** MIT and are **not** included | `vendor/stageshow` | MIT-benjitaylor-stageshow.txt |
| Open Design (nexu-io/open-design), five generic design-system packages, commit 07258801b9e4ae80553816bb1606af7aa9a63dff | Apache-2.0 | `vendor/open-design` | Apache-2.0-open-design-LICENSE.txt |
| agency-agents (msitarzewski), two persona files, commit b37b5bb33b78f2c1d6567d98e25ca818e3259219 | MIT, Copyright (c) 2025 AgentLand Contributors | `vendor/agency-agents` | MIT-agency-agents.txt |

Optional reference clones listed in `vendor/repos.lock` are not copied and not used by any agent: Open Code Review (alibaba, Apache-2.0) and safeagents (huggingface, Apache-2.0).

Ideas used without copying text (cited in the skill footers): Belcak et al., "You don't need long context" (arXiv:2611.05306); the botdirectory.ai "Claude Proxy" handoff-and-verify pattern; Alibaba Open Code Review (Apache-2.0) finding fields; the agency-agents reviewer style (msitarzewski/agency-agents); Peter Yang's no-ai-slop and blader/humanizer (both MIT, credited by coolxeo); Wikipedia "Signs of AI writing" (CC BY-SA 4.0, credited by coolxeo).

**CC BY 4.0 notice for the three Claude-BugHunter-derived skills:** adapted from Claude-BugHunter by Sachin Sharma, licensed CC BY 4.0. Changes: scope limited to an authorized one-day lab against the team's own app; all out-of-band callback, webhook, DNS-exfiltration, SSRF, cloud-metadata, external-perimeter and identity material removed; reworded and shortened. No endorsement by the original author is implied.

**Apache-2.0 notice for `lab-ui-quality/polish-moves.md`:** portions are adapted from Impeccable (Apache License 2.0, https://github.com/pbakaus/impeccable). Changes: rewritten and shortened for plain server-rendered pages; tool-specific parts removed. The licence text is in `Apache-2.0-impeccable-LICENSE.txt`. From v0.3.0 the pack also carries 16 of Impeccable's guidance files **unmodified** in `vendor/impeccable/` together with the licence and the upstream `NOTICE.md` (so there are no changes to state for those copies). Its CLI, engine, hooks, overlay and native-platform references are not included.

Third-party tools mentioned but not bundled: Mermaid (MIT) renders the diagrams on GitHub; nothing is installed for it.

The pack's own original material (agent prompts, semgrep rules, tools/ scripts, ui-check.py, svg-check.py, the icon set and example SVG, README, MAPPING) is offered under the same terms as the rest of the workshop materials.

The scanners installed by `tools/install-vm-tools.sh` are not bundled. They keep their own licences: Gitleaks (MIT), Trivy (Apache-2.0), kubeconform (Apache-2.0), ShellCheck (GPL-3.0), Semgrep CE (LGPL-2.1), Ruff (MIT).
