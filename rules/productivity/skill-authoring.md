---
paths:
  - "**/SKILL.md"
  - "rules/*/*.md"
  - ".claude/rules/*.md"
---

# Writing skills and rules

Two readers: the model that applies the file, subagents included, and a person who
reviews it. Write only what such a model would not do unprompted: this person's
choices and this project's facts.

## Skill or rule

- A rule is a convention that must hold unasked. With `paths:` it loads when a
  matching file is read, not when a new one is written; without `paths:` it is in
  every session, so keep those short.
- A skill is a procedure someone invokes. Until then the model sees only its
  `description:`, so a convention written as a skill is never read.
- `description:` says when to use the skill, not what its body says.

## Content

- One line, one decision. A line whose deletion would not change behavior goes.
- State the decision, not the argument. Give a reason, one clause, only where the
  model's default goes the other way or the edge cases depend on it. Why the file
  exists belongs in the PR.
- A line that guards against a failure seen in practice keeps its one-clause
  reason, so a later rewrite does not drop it as a default.
- One home per fact: name the skill or rule that owns it, never restate it.
- A file that overrides or defers to another says so in one line under the title.
- Defaults first, then exceptions. Case splits are tables.
- An example only where shape beats prose: one, minimal.

## Form

- No intro restating the title, no emoji, no checkboxes outside a real checklist.
- No MUST, IMPORTANT, caps or bold for emphasis: models over-apply emphasized
  instructions.
- Budget: a rule up to 60 lines, a skill body up to 120. Over it, split, or move
  reference material into a file beside `SKILL.md` that the skill reads only when
  needed.
