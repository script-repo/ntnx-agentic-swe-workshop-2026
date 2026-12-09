# Vegetation Triage acceptance checks
1. Paste the 20-row synthetic CSV. Exactly 20 unique segment rows appear, with a controlled hazard and urgency label or explicit unclear.
2. Rank by a deterministic urgency and clearance score with tie-break by segment. All three seeded urgent notes land in the top five and each row has a one-line rationale.
3. Filter down to danger tree and urgent independently or together. Each displayed row matches.
4. Move one row to an explicit position with a reason. Reload and confirm the rank and audit record persist. Any prior approval resets.
5. Approve one row and export. Exactly approved rows are present and each row is stamped “DRAFT: proposed by AI, approved by a person”. Unapproved rows and source notes are excluded.
