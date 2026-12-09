# Topic 02 facilitator rehearsal and live preflight
1. Select Topic 02 for the team; pass group, org, NAI model, seed image and MetalLB pool at staging. Validate the neutral team origin, ready team credentials and no secrets in Git.
2. Install Flux and create one team namespace per Dev, QA, and Prod. Put an authorized write-back key for the correct neutral team repo and the registry read/pull credentials only where needed. Ensure three distinct Service addresses.
3. Use a real reviewed starter change to check GHCR tag → Flux commit → Dev pod → browser. Confirm QA and Prod remain pinned.
4. Run the 20-row intake fixture. Check the three urgent notes in the top five, filters, stored override rationale, reset of previous approval and draft export. The optional 60-row fixture is scale-only.
5. Apply the visual design with screenshots and the same acceptance tests. Rehearsal used a written brief; give each team the approved reference image for the attendee exercise.
6. Promote the same image through QA and Prod by reviewed PR; rollback via PR if QA does not pass. No actual unsafe changes or field recommendations.
7. Run Lab 5 against the live NAI model using only synthetic notes. Review individual errors and evidence; mock reports cannot promote. Keep Lab 6 optional until actual bounded agent permissions and isolation are validated.
8. Runtime is an isolated exercise, no actual utility integration or production authentication. NKP `emptyDir` resets on pod replacement. Never reuse a team stack for two simultaneous scenario branches.

The scratch workflow's GHCR, K3s and Flux checks do not stand in for actual NKP networking, NAI or live OpenCode validation.
