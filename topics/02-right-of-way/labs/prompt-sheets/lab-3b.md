# 3B · Refine the UI on Dev
**01 OpenCode with image support or Claude Code chat**
> Apply the attached visual reference to the Vegetation Triage planner dashboard. Keep all existing review and export behavior and the build badge. Use generic evergreen styling, readable typography, clearly labeled stages, and visible keyboard focus. Do not copy any utility logo. Keep the change isolated to style and present desktop and narrow-screen evidence. Do not push.

If no reference is available, paste the visual direction from checkpoints/cp3b-design/design-review.md and label it a written brief, not a screenshot match.

**02 VS Code terminal**
```bash
python -m unittest discover -s tests -v
git diff --check
```
Expected: same tests pass; human compares screenshots and uses keyboard to check fields and buttons. Check for horizontal overflow outside the intentionally scrollable table. If approved, open a reviewed PR and verify a new build in Dev before Lab 4.
