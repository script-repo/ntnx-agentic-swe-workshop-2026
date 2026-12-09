# Lab 3B · numbered copy-and-paste sheet

**Use the indicated window.** Agent responses below are illustrative expectations from the rehearsal, not a recorded live OpenCode/NAI transcript. Check actual outcomes; never approve an unexpected diff.

**Outcome:** a new Dev build looks like a deliberately designed enterprise application, while all functional stories still pass. Keep the original MVP screenshot as evidence.

### Step 3B.1 · SPEC OWNER: provide the visual reference
Save the facilitator-provided or team-selected reference PNG in the team workspace as `design-reference.png` (synthetic or appropriately licensed; no real customer data, logos or credentials). Open the image in VS Code. Capture a screenshot of the current Dev application before editing.

### Step 3B.2 · AGENT OPERATOR: paste this into OpenCode or Claude Code
Attach the reference screenshot using the chat's image attachment control if the configured model supports vision. Otherwise supply the written design brief below; do not assume an image can be processed by a text-only model.

**3B.01 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
Redesign our functional MVP to match the attached visual reference. Treat it as design inspiration, not a request to copy its real brand or data. First inspect spec.md, AGENTS.md, the running web app and the lab-ui-quality skill. Propose a design plan and list files; wait for my approval.

Use a consistent modern enterprise design system: clear navigation, a restrained color palette, readable typography, generous spacing, accessible contrast, responsive cards, a clear primary action, and meaningful status badges. Put the complaint queue and urgent timer first; show classification, facts, draft and reviewer actions as distinct sections. Use plain labels rather than raw dictionaries or JSON. Keep synthetic-data labeling and the existing environment/build badge visible at bottom left.

Only change presentation and assets. Preserve all form fields, routes, database behavior, inference, deadline arithmetic, approval rules and audit history. Do not change deployment, workflow or secrets. Run the existing tests, inspect the new interface at desktop and mobile widths, show before/after screenshots and the diff, then stop for review.
```

**If the model is text-only:** describe the screenshot in words: layout, colors, component hierarchy, type, spacing and states; use the same prompt and design requirements.

### Step 3B.3 · QUALITY + SPEC OWNER: verify and approve
1. Run `MOCK_LLM=1 python -m pytest -q`. Every existing test must still pass.
2. Review the app in your browser on desktop and a narrow viewport. Submit a synthetic complaint, verify the deadline, review the draft, and test a decision. Confirm the build badge and environment are visible and no content is clipped.
3. Save before/after screenshots in `docs/design-evidence/` and a short `docs/design-review.md` noting the reference, changes and test result.
4. Approve only the presentation diff. Commit the redesign, push through the normal Lab 3 workflow and verify the **new numbered build** at the Dev URL before using it in Lab 4.

**Artifacts:** design reference, before/after screenshots, design review, tested commit, new Dev build number and image tag.

---

