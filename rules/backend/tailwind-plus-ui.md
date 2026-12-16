---
paths:
  - "internal/admin/**/*"
  - "reference/**/*.html"
---

# Tailwind Plus UI

The admin console's design system is the Tailwind Plus HTML blocks.

- A block the user references, by name, screenshot or pasted HTML, is used as shipped: markup
  structure, class names, wrapper elements, SVGs and animations verbatim. Substitute no
  "equivalent" markup, rename no class, trim nothing that looks redundant, and keep a detail
  such as `data-closed:translate-x-full` on a drawer without second-guessing it.
- Change only a block's content to fit the data: text, Go `html/template` loops and
  conditionals, HTMX attributes. Make structural or visual changes only when asked.
- Pure Tailwind and Tailwind Plus: no other component library (DaisyUI, Preline, FlyonUI,
  Headless UI ports, Alpine).

## Interactivity

- Vendor `@tailwindplus/elements` and use its elements verbatim (`<el-dialog>`,
  `<el-dropdown>`, `<el-popover>`, `<el-disclosure>`, …): they toggle the `data-*` attributes
  that drive a block's animations.
- Never hand-roll interactivity with native `<dialog>`, `<details>` or inline JS to avoid the
  dependency: the block then ships without its animations.
- HTMX is for server interactions (fragment swaps, form submits, partial updates); the
  elements own client-side open, close and transition state.

## Defaults

- Icons: Heroicons, unless the user names another pack.
- Colors: the Tailwind CSS color palette, unless the user names another.
