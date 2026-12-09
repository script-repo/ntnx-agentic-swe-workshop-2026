# Spec: Day 56 Complaint Clock Keeper (team __GRP__)
Status: draft (checkpoint example; Spec Owner initials and time required)

## Story 1: Record a complaint
As an analyst, I want to record a complaint so that it can be tracked.
### Checks
- [ ] Given synthetic text "A disputed card charge", received 2027-01-10 via phone and a test date of 2027-01-12, when I save it, then the record has an ID and shows the original text, date and channel.
### Not in this story
- Real customer records or inbound integrations.

## Story 2: Classify the complaint
As an analyst, I want a classification with reasons so that I can route work.
### Checks
- [ ] Given synthetic text "I dispute an annual credit card fee" and a mocked classification, when I classify it, then the screen shows credit_card, fees_charges, medium, flag values and a reason.
### Not in this story
- Model training or automated resolution.

## Story 3: Calculate the deadline
As an analyst, I want the deadline and remaining days so that I can prioritize.
### Checks
- [ ] Given received 2027-01-10 and today 2027-02-21, when the clock is calculated, then the deadline is 2027-03-07 and there are 14 days left.
- [ ] Given received 2028-01-10, when the deadline is calculated, then it is 2028-03-06.
- [ ] Given the complaint text asks to pause the clock, when the record is classified, then the stored deadline is unchanged.
### Not in this story
- Pauses, overrides or model-calculated deadlines.

## Story 4: Draft an acknowledgement
As an analyst, I want a draft acknowledgement so that a human can review it.
### Checks
- [ ] Given a complaint received 2027-01-10, when I request a draft, then it names 2027-03-07 and does not promise a refund or outcome.
### Not in this story
- Sending or final-response letters.

## Story 5: Review drafts and prioritize the queue
As a team lead, I want to approve, edit or reject a draft and see the urgent queue first.
### Checks
- [ ] Given a pending draft, when I choose Approve, Edit or Reject, then the decision is recorded with actor, time and action; no message is sent.
- [ ] Given complaints received 2027-01-10 and 2027-01-12 on the same test day, when the queue appears, then the earlier complaint is shown first.
### Not in this story
- Login or external audit integration.

## Not now (parking lot)
French translation, SSO, sending email, final-response letters, real customer data and real-system integration.
## Open questions
None for the fictional checkpoint; the Spec Owner still approves the draft.
