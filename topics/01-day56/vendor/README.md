# vendor/: read-only reference material

Copies of small, permissively licensed pieces of other projects, taken at a pinned commit and left unedited. Agents read them for guidance (design checklists, starter palettes, review habits). Nothing here runs, installs or fetches anything, and agents cannot edit this folder.

| Folder | From | Licence | Used by |
|---|---|---|---|
| `impeccable/` | Impeccable (Paul Bakaus), guidance files only | Apache-2.0 | `lab-ui-quality` (review and polish) |
| `emilkowalski-skills/` | Emil Kowalski's skills: break-ui catalogue, animation standards, cheatsheets | MIT | `lab-ui-quality`, `lab-worst-case-data` |
| `mengto-skills/` | Meng To's design-slop and illustration guidance (no scripts) | MIT | `lab-ui-quality`, `lab-svg-illustration` |
| `stageshow/` | Benji Taylor's Stageshow guidance (no kit, icons or brand marks) | MIT | `lab-ui-quality` (landing and feature cards only) |
| `open-design/` | five generic design-system packages (`clean`, `minimal`, `professional`, `dashboard`, `friendly`) | Apache-2.0 | `lab-ui-quality/style-starters.md` |
| `agency-agents/` | the UI Finish-Gate Reviewer and Minimal Change Engineer personas | MIT | `lab-ui-quality`, `lab-evidence-first` |

Each folder has `SOURCE.md` (repository, commit, what was left out) and its licence text. `repos.lock` pins the commits and also lists two optional reference repositories (Open Code Review, safeagents) that are not copied and not used by any agent.

Rules for anyone reading these files, human or agent:
- Some files describe tools that are not part of the lab (a command-line detector, a browser overlay, sub-agents, screenshot capture). Take the guidance and ignore the tooling.
- Keep the licence file and `SOURCE.md` with any copy you make.
- The Stageshow icons and brand marks are not MIT-licensed and are deliberately not here.

Facilitator, before the event (attendees never do this): `tools/fetch-vendor.sh verify` checks every file against `MANIFEST.sha256` offline; `tools/fetch-vendor.sh refresh` re-fetches the pinned commits and compares (read-only).
