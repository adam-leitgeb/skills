---
paths:
  - "skills/**"
  - "rules/**"
  - "lint/**"
  - "project-types.conf"
---

# Maintaining the skills repo

This repo is the source of truth for the Claude Code skills and rules its projects
sync. A skill (a workflow) is a folder `skills/<category>/<name>/` with a `SKILL.md`,
installed whole: files beside `SKILL.md`, subfolders included, ship with it; dotfiles
do not. A rule (a convention) is a file `rules/<category>/<name>.md`. A linter config a
project's own config inherits is a file `lint/<category>/<name>`, installed into
`.claude/lint/`. A
**category** is a path that exists under `skills/`, `rules/`, `lint/`, or several (e.g.
`kmp`, `productivity`). `project-types.conf` maps each project type to its categories, and
`scripts/update-skills.sh` installs every skill, rule and lint config in a type's
categories.

## Nothing to do

Adding, editing or removing a skill, rule or lint config inside an **existing**
category. The sync globs the category, so it ships on the next sync. A skill is a
`SKILL.md` whose `name:` equals its folder plus a `description:`; a rule is a markdown file
with a `paths:` list of globs in a frontmatter block that starts on line 1, or no
frontmatter at all if it must hold in every session. Which one to write, and how
to write it, is the `skill-authoring` rule.

## Must do

- **New category** (a new folder under `skills/`, `rules/` or `lint/`): map it in
  `project-types.conf` to every type that should receive it. Unmapped, it is never
  installed anywhere. Also add the folder to the README's layout tree.
- **New or renamed project type**: add it to `project-types.conf`. Every project
  names its type in its own `.claude/skills.conf`, so renaming breaks the projects
  still on the old name (their next sync stops with `unknown type`): keep the old
  name as an alias line, or update those projects.

## Before committing

Run `make check`. It fails on an unmapped category, a category the conf names that
does not exist, bad frontmatter, a rule over 60 lines or a skill body over 120, a
SwiftLint config SwiftLint complains about (skipped where swiftlint is not installed),
and a sync that fails for any type. Nothing on
GitHub runs it, so a change that skips it is unchecked. Never edit a synced copy in a
consuming project; edit the file here and the next session's sync overwrites the copy.
