# skills

My personal Claude Code **skills** and **rules** — the workflow helpers and coding
conventions I reuse across my projects, both personal and under **fosh-labs** (my
one-person studio). The files here are the single source of truth; projects get
verbatim copies that re-sync at the start of every session.

## Layout

```
skills/                # workflows you invoke, grouped by category
  common/              #   every dev project: build-ticket, focused-dev
  kmp/                 #   Kotlin Multiplatform: new-kmp-feature
  mobile/              #   device QA, for kmp and ios: qa
  productivity/        #   platform-agnostic helpers (grilling, handoff, spec-flow, write-skill, ...)
rules/                 # conventions that apply on their own; same category names,
                       # a category may exist in only one of the two trees
  common/              #   code-comments, git-commit (every session), ui-conventions
  architecture/        #   platform-agnostic: clean-architecture, viewmodel-state
  kmp/                 #   kmp-architecture, kmp-viewmodel-state (their Kotlin bindings),
                       #   kmp-swiftui-bridge, localization-kmp, android-compose-patterns, ...
  swift/               #   swiftui-patterns, swift-code-style
  ios/                 #   ios-architecture, ios-viewmodel-state (the Swift bindings, for an app
                       #   with no shared module)
  backend/             #   go-naming
  web/                 #   tailwind-plus-ui
  productivity/        #   skill-authoring
lint/                  # linter configs a project's own config inherits; same category names
  swift/               #   swiftlint-base.yml
project-types.conf     # project type -> categories: the one place this is defined
scripts/
  update-skills.sh     # the sync worker (clone-free; run against a project)
  check.sh             # repo lint: every category mapped, frontmatter valid, lint configs
                       # load, sync runs
Makefile               # `make check`
Makefile.template      # the `update_skills` target projects copy in
```

## Skills vs rules

A **skill** is a workflow someone invokes; a **rule** is a convention that applies
on its own. When to write which, how Claude Code loads each, and how to write them
is the [`skill-authoring`](rules/productivity/skill-authoring.md) rule.
`code-comments` has no `paths:` on purpose: it must also cover a brand-new file
written before anything was read.

Both are written in exactly the format Claude Code reads and installed verbatim. A
skill is installed as its whole folder: files beside `SKILL.md`, subfolders included,
ship with it; dotfiles do not. To
add or change one, edit the file here — never the synced copy in a project, which
the next session overwrites.

## Using it in a project

Copy the `update_skills` target from `Makefile.template` into the project's
Makefile (once), then run it once with the project's type:

```sh
make update_skills TYPE=kmp   # kmp / backend / ios / web / other / none
```

This clones the repo to a temp dir, installs the type's skills into
`.claude/skills/` and its rules into `.claude/rules/` (plus a
`fosh-labs-conventions.md` index the skills can point at), and cleans up after
itself. The first run also writes two files the project commits:

- `.claude/skills.conf` — the project's type and its opt-ins / opt-outs
  (see *Per-project config*).
- a `SessionStart` hook in `.claude/settings.json` — re-syncs on every new
  Claude Code session (see *Staying up to date*).

From then on a plain `make update_skills` re-syncs; nothing is asked. `TYPE=` on a
later run changes the type in `skills.conf` and keeps its other lines. Nothing
the sync installs goes into git (see *What goes in git*).

Point `SKILLS_REPO` at this repo
(`SKILLS_REPO=git@github.com:adam-leitgeb/skills.git`), or at a local clone for testing.

## SwiftLint

Types with the `swift` category also get `.claude/lint/swiftlint-base.yml`: the
mechanical half of `swift-code-style`, and overrides Google's guide where they disagree.
The rule itself carries how to run the linter and what a linter cannot check; it does
not restate what the base enforces.
The base is synced and gitignored like a rule; the project's own `.swiftlint.yml` is
committed and inherits it:

```yaml
# iosApp/.swiftlint.yml in a KMP project; drop the ../ when the file sits at the repo root
parent_config: ../.claude/lint/swiftlint-base.yml
included:
  - iosApp
```

Project paths, exclusions and project-specific custom rules go in that file. A rule
change goes in `lint/swift/swiftlint-base.yml` here.

SwiftLint does not fail when the base is missing or not found: it prints one line, lints
with the project's file and its own defaults, and exits 0, so the force-unwrap ban and
the custom rules are silently off. Two cases cause it:

- The base is not committed, so a fresh clone has none until its first sync. Anything
  that lints outside a Claude Code session (an Xcode build phase, CI) runs
  `make update_skills` first.
- SwiftLint resolves `parent_config` only for the config it was started with. Run it
  from the folder holding `.swiftlint.yml`, or pass `--config <path>/.swiftlint.yml`.

To adopt the base in a project with existing findings, run `swiftlint --fix` once, then
fix the rest or record them and lint against the record:

```sh
swiftlint lint --write-baseline .swiftlint-baseline.json
swiftlint lint --baseline .swiftlint-baseline.json
```

## Per-project config: `.claude/skills.conf`

What a project receives is decided by this file, not by arguments:

```
type: kmp
exclude: android-unittest-structure
include: go-naming
```

- `type:` — one of the types in `project-types.conf`; picks the categories.
  `none` picks nothing, so `include:` alone defines the set.
- `exclude:` — skill, rule or lint config names from those categories the project
  does not want. A name that nothing in the type matches prints a warning (typo guard).
- `include:` — names from any other category the project wants anyway; the sync
  finds them by name across the whole repo.
- `autosync: off` — do not install the session-start hook (default: on).

Names are the skill folder, or the rule or lint file without its extension
(`swiftlint-base`). Several per line, or repeat a key;
`#` starts a comment line. The sync creates the file on the first run (from
`TYPE=`, or from the type a pre-`skills.conf` manifest recorded, or by asking in
a terminal). Edit it, re-run, done.

## Staying up to date

The first sync adds this to the project's `.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup",
        "hooks": [
          {
            "type": "command",
            "command": "SKILLS_QUIET=1 GIT_SSH_COMMAND=\"ssh -o BatchMode=yes -o ConnectTimeout=5\" make -s -C \"$CLAUDE_PROJECT_DIR\" update_skills",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

Every new Claude Code session (matcher `startup`: not on resume, clear or
compact) runs `make update_skills` before the first prompt. `SKILLS_QUIET=1`
makes the script print one line — `skills: up to date (kmp: 8 skills, 12 rules)`
or `skills: updated (...)` — which lands in the session's context. Synced files
are gitignored, so a sync never dirties the tree. ssh runs in batch mode (never
prompts for a passphrase) and gives up after 5 s offline; the hook times out
after 30 s; a failing hook never blocks the session. A hand-written hook that
already mentions `update_skills` is left alone, so the entry is never duplicated.

Merging into an existing `settings.json` needs `python3` (present on every Mac
with the command-line tools). Without it the sync prints a warning and you paste
the block above by hand. To opt a project out, set `autosync: off` in
`skills.conf` and delete the entry if it is already there.

## Project types

A type is a named list of categories, defined once in `project-types.conf`
(`kmp`, `backend`, `ios`, `web`, `other` and the empty `none` today, each with a comment
on what it is for).
The README does not repeat the mapping; open that file to see what a type gets, and
edit it to add a type, add a category or remix the mapping. The next sync picks it up.

## Maintaining this repo

Adding or changing a skill or rule inside an existing category needs nothing else;
the sync globs the category. A **new category** (a new folder under `skills/`,
`rules/` or `lint/`) must be mapped to at least one type in `project-types.conf`, or it is
never installed anywhere. `make check` catches that, along with broken frontmatter
and a rule or skill over its line budget (60 lines for a rule, 120 for a skill body),
and runs the sync once per type into a throwaway folder. It runs locally, before a
commit; nothing on GitHub runs it. With SwiftLint installed it also loads the configs
under `lint/`. The rule in
`.claude/rules/maintaining-skills.md` is in context whenever a session touches
these files.

## What goes in git

Synced files are not committed; project-specific ones are. Every session re-syncs,
so a committed copy would only be one more thing to keep current.

The sync tracks exactly what it installed in `.claude/skills/.managed`. On each
run it removes only those entries before reinstalling, and it writes a generated
`.gitignore` into `.claude/skills/`, `.claude/rules/` and `.claude/lint/` that lists
exactly those entries plus itself and the manifest. **Anything not in the manifest** — a
hand-written `.claude/skills/<x>/` or a local `.claude/rules/*.md` — is never
touched and never ignored, so it is committed as usual (e.g. Guardian's
`ticket-spec`, which stays local because it's hardwired to Guardian's Notion).
Committed are also `.claude/skills.conf` and the hook in `.claude/settings.json`:
the two files a fresh clone needs for its first session to fill the folders in.

Projects that committed synced files under an older sync are migrated once: the
sync untracks them (`git rm --cached`, staged as deletions) and says how many;
commit that removal and the tree stays clean from then on. The same run deletes
the `.cursor/rules/*.mdc` pointers older syncs generated (Cursor support is gone)
and removes `.cursor/` when nothing else is left in it.
