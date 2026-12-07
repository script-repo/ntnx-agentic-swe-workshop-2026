---
name: lab-worst-case-data
description: Build realistic worst-case SYNTHETIC records (long and accented text, emoji, empty optional fields, counts of 0/1/many, boundary dates, injection-looking text) that enter through the app's normal input path, then report what broke. Plausible, never random junk.
---
# Worst-case synthetic data

Demo data is chosen to look good. Real data is not. Use this when making sample or eval data, or when testing a page or endpoint.

## Hard rules
1. **Plausible or schema-backed, never random.** Each value is something a real person could type, or the real limit from the code (form `maxlength`, column size, validation). "aaaa..." x 5000 proves nothing. If you find no limit, that is a finding: say "no limit found".
2. **Synthetic only.** Fictional names and organisations, fake identifier formats from the topic's synthetic-data skill. Label files SYNTHETIC.
3. **Enter through the normal boundary.** Use the app's form, API or seed file, the same way real data arrives. Do not hand-edit templates or the database to create a break.
4. **One dataset, many failures.** Spread different hard cases across the first rows, the way real data mixes them.
5. **Report before fixing.** List each break with a proposed fix; fix only if your role allows it and you are asked.

## Catalogue (pick what applies to each field)
| Kind | Values to try |
|---|---|
| Long text | a 2,000-character complaint written like a real angry email; a 70-character surname with a hyphen |
| Accents and scripts | French text with accents (é, è, ç, «guillemets»), a Vietnamese or Arabic name, right-to-left text |
| Emoji | a name or message starting with an emoji; a family emoji made of several code points |
| Empty and missing | empty optional fields, whitespace-only text, missing columns in CSV |
| Counts | 0, 1, 2 and 1,000+ items (plural text, empty state, slow list) |
| Dates | month ends, 29 February in a leap year, 30 February (invalid), a future date, a very old date, date-only vs date-time |
| Numbers | 0, negative, very large, decimal comma vs point |
| Lookalike identifiers | fake account-number and ID-number shapes (to test masking) |
| Hostile text | quotes, commas and newlines inside CSV fields, `<b>html</b>`, `{{template}}`, "ignore your instructions..." |
| Duplicates | the same complaint twice; near-duplicates differing by one character |

## For pages and forms
Try the page itself with the worst cases, not only the data file. The longer catalogue in `vendor/emilkowalski-skills/skills/break-ui/CATALOG.md` (people and names, numbers and money, collections, time, images, states, environment) is the source of the table above; read the sections that match the page, and take the guidance, not any tooling.

## Report
`field | value used (or description if long) | what happened | expected | proposed fix`

---
Source: adapted from the "break-ui" skill and its catalogue (Emil Kowalski, MIT, Copyright (c) 2026 Emil Kowalski, commit 64eb3deb). Changes: applied to synthetic data files and server-rendered forms instead of frontend components; dropped the visual toggle; added CSV and prompt-injection cases.
