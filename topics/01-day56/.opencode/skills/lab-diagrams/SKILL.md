---
name: lab-diagrams
description: Draw one small architecture, flow or sequence diagram as Mermaid text inside a markdown file (docs/ARCHITECTURE.md or the README) so it renders on GitHub with no tools, in plain-English names, one idea per diagram. Use only when asked or when a spec story needs a picture.
---
# Diagrams as Mermaid text

Use when the Agent Operator asks "show me how this fits together", or a story needs a flow picture. Otherwise do not draw: if a short paragraph or table says it as well, write that.

## Rules
1. **Caption first.** One sentence the diagram proves, written above it. If you cannot write it, do not draw yet.
2. **One idea, one diagram.** Pick the type: how parts connect (flowchart), who talks to whom in order (sequence), or what states something moves through (state diagram). Past about 9 boxes or 12 arrows, split into an overview and a detail.
3. **Plain-English names** a non-coder understands ("Complaint form", "Deadline calculator", "Saved complaints"), not file names or class names. Put the file or route in the box text second line only when it helps: `["Deadline calculator<br/>app/deadline.py"]`.
4. **Show only what exists.** Draw from the code you read, not from the plan. If part of it is only planned, mark it `(planned)` in its label.
5. **Text only, no embedded HTML or links.** No `click` actions, no external images, no scripts. Quote every label with double quotes.
6. **Keep the diagram next to the code**: `docs/ARCHITECTURE.md` (create it only when asked), fenced as ```` ```mermaid ````. Update it in the same change that alters the structure.
7. Never invent components, URLs, hostnames or numbers to make the picture look complete.

## Templates (tested to parse with Mermaid 11)
How the parts connect:
```mermaid
flowchart LR
  user["Staff member<br/>(browser)"] --> web["Web pages<br/>app/main.py"]
  web --> clock["Deadline calculator"]
  web --> model["Classifier<br/>(private AI endpoint)"]
  web --> db[("Saved complaints<br/>SQLite")]
```

What happens in order:
```mermaid
sequenceDiagram
  participant S as Staff member
  participant A as App
  participant M as AI endpoint
  S->>A: Submit complaint
  A->>M: Classify (complaint text as data)
  M-->>A: Product, issue, urgency
  A-->>S: Draft letter and deadline
```

States:
```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Approved: Approve
  Draft --> Rejected: Reject
  Approved --> [*]
```

## Check
- Count boxes and arrows against rule 2.
- Every name appears in the code or the spec.
- Mermaid renders in GitHub markdown without any install. This pack cannot render it offline, so keep to the three shapes above; GitHub's Mermaid version may differ from the one the templates were checked against.

---
Source: swapped from the internal "diagram-design" skill (one diagram, one idea; caption first; node budget; no invented content) and the plain-English-names and show-what-exists ideas of the internal "floorplan" skill (adapted from haydenschmitty/floorplan, MIT, Copyright (c) 2026 Hayden Smith). Those skills produce branded HTML/SVG or a Node-built interactive map; here the output is plain Mermaid text so no tool is needed. Mermaid is by the Mermaid contributors (MIT); nothing from it is bundled.
