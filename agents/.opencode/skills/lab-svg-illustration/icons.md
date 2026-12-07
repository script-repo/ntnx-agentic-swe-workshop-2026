# Inline icon set (original, public to this pack)

Drawn for this pack: 24 x 24, 2-pixel round strokes, `currentColor`, so they follow the text colour and need no image files, fonts or outside hosts. Copy the snippet you need into the template. When the icon sits next to a visible text label, keep `aria-hidden="true"`; when it is the only content of a button, put `aria-label` on the button and keep the icon hidden.

Common attributes: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">` ... `</svg>`. Below, only the inner shapes are shown.

| Name | Inner shapes |
|---|---|
| plus | `<path d="M12 5v14M5 12h14"/>` |
| check | `<path d="M5 12.5l4.5 4.5L19 7.5"/>` |
| close | `<path d="M6 6l12 12M18 6L6 18"/>` |
| alert | `<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17.2v.1"/>` |
| info | `<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 7.7v.1"/>` |
| search | `<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>` |
| edit | `<path d="M4 20h4L19 9l-4-4L4 16z"/>` |
| trash | `<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>` |
| clock | `<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>` |
| mail | `<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>` |
| user | `<circle cx="12" cy="8" r="4"/><path d="M4 20c1-4 4-6 8-6s7 2 8 6"/>` |
| file | `<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/>` |
| arrow-right | `<path d="M5 12h14M13 6l6 6-6 6"/>` |
| lock | `<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>` |

Need one that is not here? Draw a new one on the same 24-grid with the same stroke rules, run `svg-check.py`, and keep it to simple shapes. Do not add an icon package or copy icons from another project without the dependency-vetting steps.
