---
name: lab-svg-illustration
description: Make small icons and flat spot illustrations (empty states, 404 or error pages, success screens) for a plain web app by writing inline SVG by hand, using the pack's icon set and one example, then checking it with a local script. No image generators, no icon packages, no outside hosts.
---
# Icons and spot illustrations as inline SVG

Use for: button and status icons, an empty-list picture, a friendly error page, a success screen. Do not use for photos, logos, brand marks or anything that must look like a real organisation.

## Rules
1. **Inline or a local file in the app's static folder.** Never link an image, font or icon from another host. No icon package unless `lab-dependency-vetting` is followed and the human approves.
2. **Icons:** copy from `icons.md` in this folder (24 x 24, `currentColor`, round strokes). Pair every icon with visible text, or give its button an `aria-label`. Icons never carry meaning alone (an error needs words too).
3. **Illustrations:** one idea, one hero object, flat colour shapes with no gradients, filters, shadows or textures. Start from `examples/empty-state.svg` (480 x 360) and change the hero object and caption; do not scatter decoration.
   - Palette: one dark ink, one accent, one soft tint, plus white. Use the project's own colours if it has them; otherwise the three in the example. A semantic colour (error red) gets a words-too rule as above.
   - Round line caps and joins, a consistent stroke width, shapes that sit on the same ground line.
   - No people, faces or real-organisation imagery in the lab; objects only.
4. **Accessibility:** a meaningful picture has `role="img"` and a `<title>`; a decorative one has `aria-hidden="true"` and no title.
5. **Size and weight:** `viewBox` always present, width controlled in CSS, under 150 elements, nothing animated unless asked (and then respect `prefers-reduced-motion`).
6. **Check every SVG you write or change:**
   `python3 .opencode/skills/lab-svg-illustration/svg-check.py <file.svg>`
   It fails on invalid XML, a missing viewBox, `<script>`, `<foreignObject>`, `<image>`, event handlers and any external reference. Fix every ERROR before showing it. A `--` inside an XML comment is invalid and the check will catch it.
7. Never put text that contains user or model output inside an SVG built by string concatenation without escaping it. Static SVGs only.

## Style references
For the shape language (flat fills, no outlines, a small palette, one hero prop) read `vendor/mengto-skills/agent-skills/illustration/illustration-flat/SKILL.md` and its `references/craft.md`; for isometric diagrams, `illustration-isometric-mono`. Ignore the Node kits and scripts they mention; write the SVG by hand and check it with `svg-check.py`.

## How the Agent Operator sees it
You describe what you drew in one sentence ("an empty tray with a check mark, shown when there are no complaints") and show the page. You cannot see the picture; do not claim how it looks beyond what the code says. Say "not visually checked" in the report unless the operator confirms.

---
Source: swapped from the internal "illustration-flat" and "illustration-isometric-mono" skills (flat shapes without outlines, a small fixed palette, one hero prop, round caps; both by Meng To, MIT, Copyright (c) 2026 Meng To; the Node drawing kit and the character style were not carried over) and from the internal image and vector tooling used by the Visual Designer agent (image generators and desktop vector apps, which do not exist in the lab). Icons, example and checker are original to this pack.
