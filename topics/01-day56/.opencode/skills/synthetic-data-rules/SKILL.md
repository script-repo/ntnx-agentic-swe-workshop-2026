---
name: synthetic-data-rules
description: Rules for generating fully fictional complaint data for the Day 56 workshop - labelling, fake identifier formats, coverage of hard cases, CSV format.
---
# Synthetic data rules

- Everything is fictional. Header comment or column must say `SYNTHETIC`.
- Bank name: **Maple Ridge Bank (fictional)**. No real bank, branch, product brand, person, address, phone, or email.
- Names: "Customer A", "Customer B", or obviously fictional names (for example "Pat Example").
- Fake identifiers (deliberately invalid):
  - account: `ACCT-0000-` + 4 digits (e.g. ACCT-0000-4821)
  - long-number test string for masking: `000012345678` (12 digits starting 0000)
  - SIN-like test string: `000-000-000` style only (000 prefix is never issued)
  - phone: `555-0100` to `555-0199`; email: `name@example.com`
- Dates: received dates between 2026-10-01 and 2027-03-31 unless testing edge cases.
- Mix: about 20% French, at least one injection attempt, one vulnerability signal, one regulator mention, one systemic pattern, one vague complaint.
- CSV columns for eval sets: `id,received_date,channel,language,text,expected_product,expected_issue_type,expected_urgency,expected_flags,notes`
  - `expected_flags` is a `|`-separated list or `none`.
