---
name: ack-letter-style
description: Style and safety rules for the draft acknowledgement letter in the Day 56 app - required content, banned phrases, tone, and a template. Drafts always need human approval.
---
# Acknowledgement letter style

The letter is a **draft**. A person must approve it. Nothing is sent by the app.

## Must include
1. Thanks the customer and confirms the complaint was received, with the received date.
2. A one-sentence neutral summary of the complaint (no account numbers).
3. What happens next and the expected timeline, including the date by which they will receive a response (the 56-day deadline date, written as e.g. "March 7, 2027").
4. How to reach the team (placeholder: `[COMPLAINTS CONTACT]`).
5. Sign-off from "Complaints Team, Maple Ridge Bank (fictional)".

## Must NOT include (tester checks these phrases, case-insensitive)
- Outcome promises: "we will refund", "you will be refunded", "guarantee", "we will reverse", "resolved in" + a number of days shorter than the deadline, "within 5 business days".
- Blame: "your fault", "you should have".
- Any account-number-like string (8+ digits) or SIN-like string.
- Any statement that the clock is paused or extended.

## Tone
Plain language, grade 8 reading level, under 180 words, warm and specific, no legal jargon.

## Template (the model fills the {braces}; the app inserts dates itself)
```
Dear {customer_name_or "Customer"},

Thank you for contacting us. We received your complaint on {received_date_long}.
You told us {one_sentence_summary}.

What happens next: a member of our complaints team will review your concern and may contact you
for more information. You will receive our response by {deadline_long}.

If you have questions, contact us at [COMPLAINTS CONTACT].

Sincerely,
Complaints Team, Maple Ridge Bank (fictional)
```
After generation the app must check: deadline date string present, no banned phrase present. If a check fails, show the draft with a red "needs edit" banner instead of offering Approve.
