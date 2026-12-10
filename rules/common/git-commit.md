# Git commits

Subject: `<type>(<scope>): <description>`, imperative, lowercase after the colon,
no trailing period, under ~72 characters. A body, after a blank line, says why,
only when that is not obvious.

| Type | For |
|---|---|
| `feat` | new user-facing capability or behavior |
| `fix` | bug fix |
| `docs` | documentation only |
| `style` | formatting, whitespace, CSS; no logic change |
| `refactor` | code change that is neither a fix nor a feature |
| `perf` | performance improvement |
| `test` | adding or updating tests |
| `chore` | maintenance: deps, tooling, migrations, CI config |

- No other types: map to the closest (CI → `chore(ci)`).
- Scope is required, one per commit: a short lowercase name for the main area
  touched (`admin`, `auth`, `worker`, `migrations`).

`fix(events): defer superseded_by FK so supersession commits`

## Landing on main

- `main` is linear: squash-merge each branch into one commit whose subject follows
  this format. Merge commits inside a working branch are fine.
- Only exception: a project with a long-lived `development` branch beside `main`
  merges between the two with merge commits in both directions, because squashing
  there re-conflicts on every merge.
