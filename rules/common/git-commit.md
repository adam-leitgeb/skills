# Git Commits

Every commit subject line is `<type>(<scope>): <short description>`.

## Type

One of exactly these; map anything else to the closest (CI changes → `chore(ci)`):

| Type | Use for |
|------|---------|
| `feat` | new user-facing capability or behavior |
| `fix` | bug fix |
| `docs` | documentation only |
| `style` | formatting, whitespace, CSS — no logic change |
| `refactor` | code change that is neither a fix nor a feature |
| `perf` | performance improvement |
| `test` | adding or updating tests |
| `chore` | maintenance — deps, tooling, migrations, CI config |

## Scope and subject

- Scope is required: a short lowercase identifier for the primary area touched
  (`admin`, `events`, `auth`, `worker`, `ci`, `migrations`). One per commit.
- Imperative mood, lowercase after the colon, no trailing period, under ~72 chars.
- The subject says **what** changed; the body (after a blank line) says **why**
  when it is not obvious. Pass the message with a quoted heredoc so the body
  survives intact.

```
feat(admin): add offset pagination to events list
fix(events): defer superseded_by FK so supersession commits
refactor(worker): extract retry schedule into injectable dependency
chore(migrations): consolidate initial schema into single migration
```

## Landing on `main`

`main` has a strictly linear history. Every branch is **squash-merged** into one
commit whose subject follows the rules above; never a merge commit on `main`.
Merge commits inside working branches are fine.

Sole exception: a project with a long-lived `development` branch beside `main`
merges between the two with classic merge commits in both directions, because
squashing there produces repeated conflicts.
