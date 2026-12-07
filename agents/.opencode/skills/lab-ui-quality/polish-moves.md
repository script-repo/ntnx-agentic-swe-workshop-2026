# Polish moves (use when asked, or when review finds the matching problem)

Each move changes as little as possible, one page at a time, and ends with the checks in `SKILL.md`. Show the plan first if it touches more than one template.

## Distill - remove what does not earn its place
Use when a page feels busy or has several competing actions.
1. Name the one thing a visitor should do on this page. If there are two, the page is probably two pages.
2. For every element: what job does it do? If removing it loses nothing, remove it (repeated headings, labels that restate the heading, helper text that repeats the label, decorative borders and shadows, cards used only for spacing).
3. Keep one primary action; demote the rest to links or secondary buttons; hide rarely used options behind a clearly labelled "More options".
4. Reduce variety: one font family, three or four text sizes, one spacing scale, one accent colour plus neutrals. Semantic colours stay, with words or icons.
5. Simplify words: specific verbs ("Save changes", not "Submit"), active voice, no jargon, say each thing once.
Do not remove: required fields, error messages, anything the spec's acceptance checks rely on, accessibility labels.

## Clarify - make the words do their job
Use when a message, label or error could be misread.
- Read the whole path a user takes, not single strings. Use one noun and one verb for each concept everywhere.
- For each state decide: the one fact needed now, the action available next, anything that changes the decision, and the right tone for that moment.
- Buttons name the result ("Approve letter"). Destructive actions name the object and the consequence; prefer undo over "Are you sure?"; if you confirm, the button repeats the action, never "Yes" or "OK".
- Forms: a persistent label (a placeholder is an example, not a label); state the format and rules before submit; validation says what to fix and how, never blames the user, and sits next to the field.
- Errors answer: what failed, why if known and useful, what to do now. No internal codes as the main message. No promises the app cannot keep.
- Empty states: explain why it is empty (first use, no results, filter, no permission, failure) and offer the next useful action. Loading text names the real operation; never invent progress.
- Do not change factual claims, legal meaning or domain terms from the spec; ask first.

## Harden - survive real inputs
Use before calling a page done. Pair with `lab-worst-case-data`.
- Very long text, empty values, one item, a thousand items, accents, emoji, right-to-left text.
- Text overflow: long words wrap (`overflow-wrap: anywhere`); flex or grid children that hold text get `min-width: 0`; truncated text keeps the full value reachable (title or detail view).
- Server errors, slow responses and validation failures each show a readable message and leave the form usable.
- Never trust that a field exists or is well-formed; the page renders something sensible when it is missing.
- Double submits: disable the submit button while a request runs, or make the action safe to repeat.
- Dates and numbers formatted in one place, with the project's format.

## Interaction details (small, cheap, visible)
Pressed state on buttons; focus ring that is never removed without a replacement; transitions on named properties (`transition: transform 150ms ease, opacity 150ms ease`, not `all`); motion kept to `transform` and `opacity`; hover effects only for devices with real hover; a reduced-motion fallback. If the app has no animation, add none.

---
Sources: Distill, Clarify and Harden are adapted and shortened from Impeccable by Paul Bakaus (Apache License 2.0, https://github.com/pbakaus/impeccable, commit b49177d, engine 0.1.27); changes: rewritten for plain server-rendered pages, framework- and tool-specific parts removed, the Impeccable CLI, hooks and live overlay not used. Interaction details adapt "ui-interaction-craft" (Emil Kowalski, MIT). Removal test and review ordering adapt "audit-ai-design-slop" (Meng To, MIT).
