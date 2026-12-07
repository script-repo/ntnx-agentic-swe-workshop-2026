---
name: lab-ui-quality
description: One quality gate for the plain server-rendered pages of a workshop app, used when building and when reviewing - a short design contract and starter colours, hierarchy, honest content, all states, escaped output, readable on phone and laptop, small interaction details, restraint - with a local HTML check and contrast calculator. Review mode reports evidence first, ends in a PASS or HOLD, and waits for approval before changing anything.
---
# Page quality (build gate and review)

Workshop apps are simple forms and lists. The goal is a page a staff member can use on the first try, not a showcase. This one skill covers building, polishing and reviewing; `polish-moves.md` in this folder has the longer how-to for each move.

## Before building a screen: the design contract
Write these five lines in the task notes (or `docs/DESIGN.md`) before the first page; a reviewer uses the same lines:
- **User and job** - who uses this screen and what they must finish.
- **First thing the eye must find** - the object, status or decision (for example "complaints due today").
- **Primary action** - one, in plain words.
- **Density** - compact, balanced or spacious, and why.
- **Forbidden defaults** - generic patterns this screen will not use (equal-weight stat cards, decorative gradients, a hero where a list is needed).
Then pick a starter palette and type scale from `style-starters.md` (five choices, contrast already checked and fixed) instead of inventing colours. `references.md` lists longer reading for when you need it.

## Build gate: check before keeping a page
- **Hierarchy** - the main action ("Submit complaint") is obvious; one primary button per page; everything else is quieter.
- **Honest content** - no invented numbers, logos, testimonials, ratings or "AI-powered" badges. Labels say what the field is. Sample data on screen is marked SYNTHETIC.
- **States** - every list has an empty state that says what to do next; forms show errors next to the field and keep what was typed; long actions say something is happening; success says what happens next. Errors say what failed and what to do, never an internal code.
- **Counts and dates** - "1 complaint", "2 complaints", "0 complaints"; one date format everywhere.
- **Escaping** - user text and model output are HTML-escaped when rendered. Never mark them safe. Show line breaks with CSS (`white-space: pre-wrap`).
- **Readable everywhere** - works at 320 px wide and at 200% zoom; long words and emails wrap (`overflow-wrap: anywhere`); flex or grid text columns get `min-width: 0`.
- **Access basics** - every input has a `<label>`; buttons are `<button>`; visible focus outline; one `<h1>`; `lang` and `<title>` set; the page works without hover; colour is never the only signal.
- **System, not decoration** - one font family (the system one), 3 to 4 text sizes, one spacing scale, one accent colour plus neutrals, plus semantic colours (success, warning, error) that always come with words or an icon. No gradients, glows, glass, animation or icon tiles unless the topic asks. No card inside a card; use spacing and alignment for grouping.
- **Small interaction details** - pressable things get a visible pressed state (`transform: scale(0.97)` on `:active`, about 150 ms, on `transform` and `opacity` only); hover styles only inside `@media (hover: hover) and (pointer: fine)`; any motion has a `prefers-reduced-motion: reduce` fallback; nothing enters from `scale(0)` (start near 0.95 with opacity); capsule-shaped chips and buttons need more inline than block padding (for example `0.5em 1em`) so the label does not look squeezed by the curve.
- **Contrast** - check text colours instead of guessing: `python3 .opencode/skills/lab-ui-quality/ui-check.py contrast "#333333" "#ffffff"` (needs 4.5:1 for normal text), or the whole palette at once with `ui-check.py tokens app/static/tokens.css`.
- **Worst-case data** - view the page with long, accented, empty and one-item data from `lab-worst-case-data` before calling it done.

## Local check (after any change to a page or template)
With the app running: `python3 .opencode/skills/lab-ui-quality/ui-check.py url http://localhost:8000/` (localhost only), or `... html <file.html>`. It fails on outside-host scripts, styles and images, inline event handlers, images without `alt`, and form fields without a label; it warns on a missing `lang`, `<title>`, viewport tag or not exactly one `<h1>`. It reads markup only. It cannot see layout or colour, so say "not visually checked" in the report unless the Agent Operator confirms the look.

## Review mode ("review this page", "what looks off?")
Read-only. Report, then wait for "go" before editing.
1. **Checked scope** - which page, state, and screen width you actually looked at, and how (markup, source, `ui-check.py`). Anything not seen is "unknown".
2. **Findings** (5 to 8, grouped by root cause), each with concrete evidence (file and line, element, or the exact text) and its harm:
   `P0` blocks the task or is a serious accessibility or fake-proof problem; `P1` hurts comprehension, trust or navigation; `P2` repeated decoration or inconsistency; `P3` minor.
   Class: **quality defect** (unclear main action, low contrast, overflow, missing state, unlabeled field, broken link) or **slop pattern** (stacked glow/gradient/glass, the same card for everything, icon-heading-text tiles, invented proof, motion that delays reading).
3. **Removal test** for every candidate: what job does it do? If it is removed and nothing is lost, remove it; otherwise make the smallest fix using the page's existing styles. Remove before restyling. Do not recommend a new font, palette or layout unless asked.
4. End with the one change that would help most, then a gate line: **UI gate: PASS** (the first thing to find and the primary action are clear at the widths and states you checked, no forbidden default without a reason) or **UI gate: HOLD** with a short "Required before PASS" list where each item names the state or width to re-check. Never PASS something you did not look at.
Do not guess whether a design "looks AI-made", do not give scores, and do not call a technique bad in isolation (a gradient or a card can be intentional).

## Do not
- Add a frontend framework, build step or CDN script for looks. Keep to the project's stack.
- Load fonts, images, icons or scripts from outside hosts. For icons and pictures use `lab-svg-illustration`.

---
Source: folds together adaptations of "no-ai-design-slop" and "audit-ai-design-slop" (MengTo/skills, MIT, Copyright (c) 2026 Meng To, commit 3cc93458), "ui-interaction-craft" and "mobile-native" (Emil Kowalski, MIT, Copyright (c) 2026 Emil Kowalski) and the pill-padding rule that the Visual Designer agent keeps (from an internal recipe by Diego Haz; only the principle is used, not its formulas). `polish-moves.md` adapts parts of Impeccable by Paul Bakaus (Apache-2.0, github.com/pbakaus/impeccable; see LICENSES/). The design contract and the PASS/HOLD gate adapt the "UI Finish-Gate Reviewer" persona in agency-agents (MIT, vendored under `vendor/agency-agents`). The starter palettes come from five generic packages of Open Design (Apache-2.0, vendored under `vendor/open-design`, with the contrast fixes listed in `style-starters.md`). `ui-check.py` is original to this pack.
