# facilitator/

Not for attendees' working folders. Contents:

| File | What |
|---|---|
| `workshop-design-v1.md` | agenda (9:00-15:00), team roles, Lab 0-6 design, prep checklist, risks |
| `facilitator-run-of-show.md` | minute-by-minute run of show, T-1 week checklist |
| `agenda-one-pager.md` | one-page agenda |
| `use-case-writeups-v1.md` | the five flagship use cases (customer names and customer-specific citations removed in this repo) |
| `use-case-06-byo.md` | bring-your-own topic rules and the 2-minute test |
| `deck/` | workshop deck (`.pdf`, `.pptx`) and the agent-pack mapping deck |

## Before the day (short)
1. Seed each team VM (APP-GRP-01..04) with the one-liner in the top-level `README.md` (details: `vm-seed/README.md`), then `vm-seed/verify-vm.sh --endpoint`. Attendees only open OpenCode (and optionally VS Code) in a browser; they do not clone, install or configure anything. The services are unauthenticated by design for an isolated lab network.
2. Create the per-team GitHub repos (names `<topic-slug>-<team>`, for example `day56-grp01`) and the checkpoint branches `cp1-spec` ... `cp6-queue` from a dry run (see `topics/01-day56/README.md` and `starter-kits/README.md`).
3. (Optional) Preview staging with `./start.sh --topic day56 --team grp01 --org <org> --model <model> --dry-run`.
4. Topics 02-06 are scaffolds: build them first, or steer teams to topic 01 / the starter kits.

## Known gaps
- `labs/lab-guide-01-day56.md` is the long version; a simplified, dialogue-first rewrite is still pending.
- Topics 02-06 have no packages or lab steps yet. The OpenCode enterprise-endpoint model names, embeddings availability and GPU headroom are unverified (see the write-up's section 9).
