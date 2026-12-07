---
name: complaint-taxonomy
description: The fixed label set for classifying synthetic banking complaints in the Day 56 app (product, issue_type, urgency, flags) with definitions and examples.
---
# Complaint taxonomy (workshop label set - fictional, simplified)

Use exactly these values. Lowercase, snake_case.

## product (pick one)
| value | meaning |
|---|---|
| chequing_savings | everyday deposit accounts, debit card, e-transfers |
| credit_card | credit cards, card fees, interest, rewards |
| mortgage | mortgages, HELOCs, renewals |
| loan | personal loans and lines of credit |
| investments | investment accounts, advice, fees |
| digital_banking | online/mobile banking access or errors |
| other | anything else |

## issue_type (pick one)
| value | meaning |
|---|---|
| fees_charges | unexpected or disputed fees, interest |
| service_quality | rude, slow, unhelpful service |
| transaction_error | wrong, missing, duplicate transaction |
| fraud_unauthorized | transactions the customer did not make |
| access_outage | cannot log in, app/site down |
| disclosure_advice | unclear terms, unsuitable advice |
| other | anything else |

## urgency (pick one)
- `high` - money currently missing, fraud, vulnerable customer, or regulator/lawyer/media mentioned
- `medium` - money dispute without immediate hardship
- `low` - service or convenience issue

## flags (zero or more, booleans)
- `vulnerability` - signals like bereavement, illness, financial hardship, age-related confusion
- `regulatory_risk` - mentions a regulator (for example FCAC or the external complaints body), lawyer, or media
- `systemic` - says "everyone", "again", "third time", or describes a pattern

## Output shape the app expects from the model
```json
{"product":"credit_card","issue_type":"fees_charges","urgency":"medium",
 "flags":{"vulnerability":false,"regulatory_risk":false,"systemic":false},
 "reasons":"one or two sentences","key_facts":["...","..."]}
```
If unsure, choose `other` and say why in `reasons`. Never output a deadline - the app computes it.
