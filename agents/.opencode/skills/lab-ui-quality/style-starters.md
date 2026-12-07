# Starter styles and the screen brief

Use this when a new app has no look yet. Pick one style, write its colours into the app's own stylesheet, add the fixes below, and run the check. Do not hand-pick hex values.

## 1. The screen brief (6 lines, before the first page)
Adapted from the one-page job brief the Visual Designer agent uses for creative work, cut down to what a form-and-list app needs.
```
Purpose:    what this screen must achieve, in one sentence
Audience:   who uses it and on what device (phone, laptop)
Copy:       the exact labels and messages that matter (from the spec, not invented)
Style:      one of clean | minimal | professional | dashboard | friendly
Constraints: accessibility (4.5:1 text), no outside fonts or scripts, 320 px wide
Done when:  the checks below pass and the design contract in SKILL.md is filled in
```
Then confirm in one line: "I will build <screen> for <audience>, in the <style> style; done when <criteria>."

## 2. Choose a style
| Style | Feel | Use for |
|---|---|---|
| `clean` (default) | white, black accent, quiet | forms and case lists; the safe choice |
| `minimal` | same idea, lighter greys | very simple one-screen tools |
| `professional` | pale blue page, blue accent | staff tools that should feel formal |
| `dashboard` | cool grey page, sky-blue accent | tables, counts, status boards |
| `friendly` | warm cream page, orange accent | public-facing or low-stakes tools |

Each style is the file `vendor/open-design/design-systems/<style>/tokens.css` (plus a `DESIGN.md` describing its intent). Read the `tokens.css`, then write its contents into `app/static/tokens.css` (use the file tools; no copy command is needed) and link it from the base template with `<link rel="stylesheet" href="/static/tokens.css">`. Fonts: keep the system font stack from the file; do not load Inter or any other font from an outside host.

## 3. Add the contrast fixes
The starter files as published fail the 4.5:1 text rule for some pairs (measured with `ui-check.py tokens` on the pinned commit). Append the block for your style at the end of `app/static/tokens.css`; later lines win.

```css
/* clean */        :root { --success: #148140; --warn: #9b651a; --border-strong: #8d8d8d; }
/* minimal */      :root { --muted: #737373; --success: #158543; --warn: #9b651a; --border-strong: #8e8e8e; }
/* professional */ :root { --danger: #cb3939; --success: #0f8139; --warn: #9f6500; --border-strong: #868d97; }
/* dashboard */    :root { --muted: #617086; --danger: #cb3939; --success: #057f58; --warn: #9f6500;
                           --accent: #0476a8; --accent-on: #ffffff; --border-strong: #878e96; }
/* friendly */     :root { --muted: #756b8c; --danger: #c93e41; --success: #228045; --warn: #976510;
                           --accent: #be4e00; --border-strong: #938c74; }
```
Use `var(--border-strong)` for the outline of inputs (needs 3:1); `var(--border)` is for quiet dividers only.

## 4. Check it
`python3 .opencode/skills/lab-ui-quality/ui-check.py tokens app/static/tokens.css`
Every row must say PASS (the `INFO` row for decorative borders is expected). If a row says LARGE-ONLY or FAIL, do not use that colour for body-size text; change it, or use it only for large text or non-text shapes. If you change a colour, run the check again. With the fixes above applied, all five styles passed this check when this pack was built.

Colour is still never the only signal: pair success, warning and error colours with words or an icon (`lab-svg-illustration` has one).

---
Source: the five token files and their design notes are from Open Design (nexu-io/open-design, Apache-2.0, commit 07258801b9e4ae80553816bb1606af7aa9a63dff), copied unmodified into `vendor/open-design`; the fix values above are this pack's own, found with `ui-check.py tokens`. The brief is adapted from the Visual Designer agent's job brief. Licences are in `vendor/` and `LICENSES/`.
