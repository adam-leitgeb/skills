#!/usr/bin/env bash
#
# update-skills.sh — sync centralized skills + rules into a project.
#
# Run from a project directory (the Makefile does this after cloning the repo):
#   scripts/update-skills.sh [--type kmp|backend|ios|web|other|none] [--project DIR] [--quiet]
#
# Behavior:
#   * Reads the project's choices from <project>/.claude/skills.conf: its `type`
#     (resolved to categories via project-types.conf) plus optional `include` /
#     `exclude` lists of skill and rule names. Creates the file on the first run
#     (from --type, from the previous manifest's type, or by asking).
#   * Installs every skill in those categories into <project>/.claude/skills/
#     and every rule into <project>/.claude/rules/, both verbatim. A category's
#     lint configs (lint/<category>/*) go into <project>/.claude/lint/, for the
#     project's own linter config to inherit.
#   * Removes ONLY what a previous run installed (tracked in a manifest), so
#     project-specific skills and hand-written rules are preserved.
#   * Keeps synced files out of git: writes a generated .gitignore into each
#     folder listing exactly what it installed (and itself), and untracks
#     synced files an earlier sync committed. Project-specific skills and rules
#     in the same folders stay committable.
#   * Installs a SessionStart hook into <project>/.claude/settings.json so every
#     new Claude Code session re-runs `make update_skills` (skip with
#     `autosync: off` in skills.conf).
#   * --quiet (or SKILLS_QUIET=1 in the environment, as the hook sets it) prints
#     one summary line instead of the progress output.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_ROOT="$REPO_DIR/skills"
RULES_ROOT="$REPO_DIR/rules"
LINT_ROOT="$REPO_DIR/lint"
TYPES_CONF="$REPO_DIR/project-types.conf"

PROJECT_DIR="$PWD"
TYPE=""
QUIET="${SKILLS_QUIET:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --type)    TYPE="$2"; shift 2 ;;
    --project) PROJECT_DIR="$(cd "$2" && pwd)"; shift 2 ;;
    --quiet)   QUIET=1; shift ;;
    -h|--help)
      grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

[[ -f "$TYPES_CONF" ]] || { echo "missing $TYPES_CONF" >&2; exit 1; }
if [[ "$PROJECT_DIR" == "$REPO_DIR" ]]; then
  echo "refusing to install into the skills repo itself" >&2; exit 1
fi

say() { [[ -n "$QUIET" ]] || echo "$@"; }

available_types() { grep -vE '^[[:space:]]*#|^[[:space:]]*$' "$TYPES_CONF" | sed -E 's/:.*//' | tr -d ' '; }
categories_for()  { { grep -E "^[[:space:]]*$1[[:space:]]*:" "$TYPES_CONF" || true; } | sed -E 's/^[^:]*:[[:space:]]*//'; }
# known_type <type>: fails loudly on a type project-types.conf does not define.
known_type() {
  [[ -n "$1" ]] && available_types | grep -qx -- "$1" \
    || { echo "unknown type '$1' (have: $(available_types | paste -sd' ' -))" >&2; return 1; }
}

CLAUDE_DIR="$PROJECT_DIR/.claude"
CLAUDE_SKILLS="$CLAUDE_DIR/skills"
CLAUDE_RULES="$CLAUDE_DIR/rules"
CLAUDE_LINT="$CLAUDE_DIR/lint"
CURSOR_RULES="$PROJECT_DIR/.cursor/rules"   # MIGRATION (remove once every project synced once, 2026-12): cleanup of old Cursor pointers
CONF="$CLAUDE_DIR/skills.conf"
SETTINGS="$CLAUDE_DIR/settings.json"
MANIFEST="$CLAUDE_SKILLS/.managed"
RULES_INDEX="fosh-labs-conventions.md"

# --- project config -------------------------------------------------------
# `key: value value ...`; a key may repeat, its values accumulate.
conf_get() {
  [[ -f "$CONF" ]] || return 0
  { grep -E "^[[:space:]]*$1[[:space:]]*:" "$CONF" || true; } | sed -E 's/^[^:]*:[[:space:]]*//' | tr '\n' ' '
}

write_conf() {
  mkdir -p "$CLAUDE_DIR"
  {
    echo "# fosh-labs/skills — what \`make update_skills\` installs into this project."
    echo "# Edit, then run \`make update_skills\` (or start a new Claude Code session)."
    echo "#"
    echo "# type:     one of $(available_types | paste -sd'/' -) — picks the categories of"
    echo "#           skills, rules and lint configs (see project-types.conf in the"
    echo "#           skills repo);"
    echo "#           \`none\` starts empty, so \`include:\` alone defines the set."
    echo "# exclude:  what this project does not want from those categories."
    echo "# include:  what this project wants anyway from other categories."
    echo "#           Names are the skill folder, or the rule or lint file without its"
    echo "#           extension; list several per line or repeat the key."
    echo "# autosync: off — do not install the SessionStart hook that re-syncs on"
    echo "#           every new Claude Code session (default: on)."
    echo "type: $1"
    echo "# exclude:"
    echo "# include:"
  } > "$CONF"
}

CONF_CREATED=""
if [[ -n "$TYPE" ]]; then
  known_type "$TYPE" || exit 1          # validate before anything is written
  if [[ -f "$CONF" ]]; then
    # keep the user's include/exclude lines, swap the type (first `type:` line
    # wins; any further ones are dropped)
    tmp_conf="$(mktemp)"
    awk -v t="$TYPE" '
      /^[[:space:]]*type[[:space:]]*:/ { if (!done) { print "type: " t; done=1 }; next }
      { print }
      END { if (!done) print "type: " t }
    ' "$CONF" > "$tmp_conf"
    cat "$tmp_conf" > "$CONF"; rm -f "$tmp_conf"   # keep the conf's own file mode
  else
    write_conf "$TYPE"; CONF_CREATED=1
  fi
elif [[ ! -f "$CONF" ]]; then
  # MIGRATION (remove once every project synced once, 2026-12): projects synced
  # before skills.conf existed recorded their type in the manifest.
  if [[ -f "$MANIFEST" ]] && grep -q '^type=' "$MANIFEST"; then
    TYPE="$(sed -n 's/^type=//p' "$MANIFEST" | head -1)"
    known_type "$TYPE" || exit 1
    write_conf "$TYPE"; CONF_CREATED=1
  elif [[ -z "$QUIET" ]] && { : </dev/tty; } 2>/dev/null; then
    echo "Project: $PROJECT_DIR"
    echo "Available types: $(available_types | paste -sd' ' -)"
    printf "Project type? " > /dev/tty
    read -r TYPE < /dev/tty
    known_type "$TYPE" || exit 1
    write_conf "$TYPE"; CONF_CREATED=1
  else
    echo "skills: no $CONF — run \`make update_skills TYPE=<$(available_types | paste -sd'|' -)>\` once" >&2
    exit 1
  fi
fi

TYPES_IN_CONF="$(conf_get type)"
TYPE="$(echo "$TYPES_IN_CONF" | awk '{print $1}')"
[[ -n "$TYPE" ]] || { echo "$CONF has no \`type:\` line" >&2; exit 1; }
[[ "$(echo "$TYPES_IN_CONF" | wc -w | tr -d ' ')" == 1 ]] \
  || echo "  warning: $CONF has more than one type — using '$TYPE', fix the file" >&2
known_type "$TYPE" || { echo "  (in $CONF)" >&2; exit 1; }
CATEGORIES="$(categories_for "$TYPE")"   # empty for a type like `none`
INCLUDE="$(conf_get include)"
EXCLUDE="$(conf_get exclude)"
AUTOSYNC="$(conf_get autosync | tr -d ' ')"

say "Type '$TYPE' -> categories: ${CATEGORIES:-(none)}"
[[ -z "$EXCLUDE" ]] || say "Excluding: ${EXCLUDE% }"
[[ -z "$INCLUDE" ]] || say "Including: ${INCLUDE% }"

in_list() { local x; for x in $2; do [[ "$x" == "$1" ]] && return 0; done; return 1; }

# Fingerprint of everything the sync may touch, to tell "updated" from "up to date".
tree_hash() {
  ( cd "$PROJECT_DIR" && { find .claude/skills .claude/rules .claude/lint .cursor/rules -type f 2>/dev/null || true; } \
      | LC_ALL=C sort | while IFS= read -r f; do printf '%s\n' "$f"; cat "$f"; done | shasum | cut -d' ' -f1 )
}
BEFORE="$(tree_hash)"

# --- remove what a previous run installed --------------------------------
# MIGRATION (remove once every project synced once, 2026-12): `rule:` entries
# are the Cursor pointers older syncs generated; they are removed for good, and
# the leftover .cursor/rules/ folder goes when it is empty.
# PREVIOUSLY_MANAGED collects every path an earlier sync owned (project-relative),
# so the git migration below can untrack them even when they are not reinstalled.
declare -a PREVIOUSLY_MANAGED=()
if [[ -f "$MANIFEST" ]]; then
  while IFS= read -r line; do
    name="${line#*:}"
    [[ -n "$name" && "$name" != */* ]] || continue   # never rm a whole directory
    case "$line" in
      skill:*)       rm -rf "${CLAUDE_SKILLS:?}/$name"; PREVIOUSLY_MANAGED+=(".claude/skills/$name") ;;
      claude-rule:*) rm -f  "${CLAUDE_RULES:?}/$name";  PREVIOUSLY_MANAGED+=(".claude/rules/$name") ;;
      lint:*)        rm -f  "${CLAUDE_LINT:?}/$name" ;;   # never committed by a sync: nothing to untrack
      rule:*)        rm -f  "${CURSOR_RULES:?}/$name";  PREVIOUSLY_MANAGED+=(".cursor/rules/$name") ;;
    esac
  done < "$MANIFEST"
  rm -f "$MANIFEST"
fi
# Only the pointers above were the sync's; anything else in .cursor/ is the user's.
{ rmdir "$CURSOR_RULES" && rmdir "$PROJECT_DIR/.cursor"; } 2>/dev/null || true

mkdir -p "$CLAUDE_SKILLS" "$CLAUDE_RULES"

# The `paths:` globs from the first frontmatter block, to validate a rule's frontmatter.
get_globs() {
  awk '
    NR==1 && /^---[[:space:]]*$/ { fm=1; next }
    fm && /^---[[:space:]]*$/    { exit }
    fm && /^paths:[[:space:]]*\[.*\][[:space:]]*$/ {      # inline list: paths: ["a", "b"]
      v=$0; sub(/^paths:[[:space:]]*\[/,"",v); sub(/\][[:space:]]*$/,"",v)
      gsub(/["'\''[:space:]]/,"",v); g=v; exit
    }
    fm && /^paths:[[:space:]]*$/ { inp=1; next }
    inp && /^[[:space:]]+-/ {
      v=$0; sub(/^[[:space:]]*-[[:space:]]*/,"",v); gsub(/"/,"",v); gsub(/[[:space:]]+$/,"",v)
      g = g (g==""?"":",") v; next
    }
    inp && /^[^[:space:]]/ { exit }
    END { print g }
  ' "$1"
}

# --- install selected skills + rules --------------------------------------
declare -a INSTALLED_SKILLS=()
declare -a INSTALLED_CLAUDE_RULES=()
declare -a INSTALLED_LINT=()
declare -a MATCHED_EXCLUDES=()

# A skill is installed as its whole folder: SKILL.md and every regular file beside it
# (reference material the skill reads on demand), subfolders included, symlinks
# followed. Dotfiles and dot-folders (.DS_Store) stay behind.
install_skill() {
  local skill_md="$1" src name rel
  src="$(dirname "$skill_md")"
  name="$(basename "$src")"
  in_list "$name" "${INSTALLED_SKILLS[*]:-}" && return 0
  if grep -q '^paths:' "$skill_md"; then
    echo "  warning: skill $name has paths: — a convention that applies on its own belongs in rules/" >&2
  fi
  while IFS= read -r rel; do
    mkdir -p "$CLAUDE_SKILLS/$name/$(dirname "$rel")"
    cp "$src/$rel" "$CLAUDE_SKILLS/$name/$rel"
  done < <(cd "$src" && find -L . \( -name '.*' ! -name . \) -prune -o -type f -print | sed 's|^\./||' | LC_ALL=C sort)
  INSTALLED_SKILLS+=("$name")
}

install_rule() {
  local rule_md="$1" name
  name="$(basename "$rule_md" .md)"
  in_list "$name.md" "${INSTALLED_CLAUDE_RULES[*]:-}" && return 0
  if grep -q '^paths:' "$rule_md" && [[ -z "$(get_globs "$rule_md")" ]]; then
    echo "  warning: rule $name — paths: must be a YAML list inside a closed frontmatter block" >&2
  fi
  cp "$rule_md" "$CLAUDE_RULES/$name.md"
  INSTALLED_CLAUDE_RULES+=("$name.md")
}

# A lint config is named in include/exclude without its extension (swiftlint-base).
install_lint() {
  local lint_file="$1" name
  name="$(basename "$lint_file")"
  in_list "$name" "${INSTALLED_LINT[*]:-}" && return 0
  mkdir -p "$CLAUDE_LINT"
  cp "$lint_file" "$CLAUDE_LINT/$name"
  INSTALLED_LINT+=("$name")
}

# excluded <name>: true when skills.conf opts out of it.
excluded() {
  in_list "$1" "$EXCLUDE" || return 1
  in_list "$1" "${MATCHED_EXCLUDES[*]:-}" || MATCHED_EXCLUDES+=("$1")
  return 0
}

for cat in $CATEGORIES; do
  skills_dir="$SKILLS_ROOT/$cat"
  rules_dir="$RULES_ROOT/$cat"
  lint_dir="$LINT_ROOT/$cat"
  [[ -d "$skills_dir" || -d "$rules_dir" || -d "$lint_dir" ]] || { say "  (no such category: $cat — skipping)"; continue; }

  for skill_md in "$skills_dir"/*/SKILL.md; do
    [[ -e "$skill_md" ]] || continue
    excluded "$(basename "$(dirname "$skill_md")")" && continue
    install_skill "$skill_md"
  done

  for rule_md in "$rules_dir"/*.md; do
    [[ -e "$rule_md" ]] || continue
    excluded "$(basename "$rule_md" .md)" && continue
    install_rule "$rule_md"
  done

  for lint_file in "$lint_dir"/*; do
    [[ -f "$lint_file" ]] || continue
    name="$(basename "$lint_file")"
    excluded "${name%.*}" && continue
    install_lint "$lint_file"
  done
done

# `include:` names from any category, found by name across the whole repo.
for name in $INCLUDE; do
  found=""
  while IFS= read -r skill_md; do install_skill "$skill_md"; found=1; done \
    < <(find "$SKILLS_ROOT" -type f -path "*/$name/SKILL.md")
  while IFS= read -r rule_md; do install_rule "$rule_md"; found=1; done \
    < <(find "$RULES_ROOT" -type f -name "$name.md")
  while IFS= read -r lint_file; do
    base="$(basename "$lint_file")"
    [[ "${base%.*}" == "$name" ]] || continue   # not swiftlint-base.v2.yml for swiftlint-base
    install_lint "$lint_file"; found=1
  done < <(find "$LINT_ROOT" -type f -name "$name.*" 2>/dev/null)
  [[ -n "$found" ]] || echo "  warning: include: no skill, rule or lint config named '$name' in the skills repo" >&2
done
for name in $EXCLUDE; do
  in_list "$name" "${MATCHED_EXCLUDES[*]:-}" \
    || echo "  warning: exclude: '$name' is not a skill, rule or lint config type '$TYPE' installs — typo?" >&2
done

# --- index rule: where the conventions live (skills refer to them by name) --
{
  echo "# fosh-labs conventions"
  echo ""
  echo "Project conventions are rules in \`.claude/rules/\`. A rule with \`paths:\` is in"
  echo "context whenever a matching file is read; when a skill points you to one by name"
  echo "and it is not in context yet, read it before writing:"
  echo ""
  for rule in ${INSTALLED_CLAUDE_RULES[@]+"${INSTALLED_CLAUDE_RULES[@]}"}; do
    echo "- \`${rule%.md}\` — \`.claude/rules/$rule\`"
  done
} > "$CLAUDE_RULES/$RULES_INDEX"
INSTALLED_CLAUDE_RULES+=("$RULES_INDEX")

# --- write manifest -------------------------------------------------------
{
  echo "# Managed by fosh-labs/skills — do not edit by hand."
  echo "# Skills/rules NOT listed here are project-specific and preserved across syncs."
  echo "# What gets installed is chosen in .claude/skills.conf."
  # `${arr[@]+"${arr[@]}"}`: an empty array is a `set -u` error in macOS's bash 3.2
  for name in ${INSTALLED_SKILLS[@]+"${INSTALLED_SKILLS[@]}"};             do echo "skill:$name"; done
  for rule in ${INSTALLED_CLAUDE_RULES[@]+"${INSTALLED_CLAUDE_RULES[@]}"}; do echo "claude-rule:$rule"; done
  for name in ${INSTALLED_LINT[@]+"${INSTALLED_LINT[@]}"};                 do echo "lint:$name"; done
} > "$MANIFEST"

# --- keep synced files out of git ------------------------------------------
# Each folder gets a generated .gitignore naming what the sync put there, plus
# itself, so a sync never dirties the tree and a fresh clone has nothing to
# ignore until its first sync fills the folder in. Project-specific files in
# the same folders are not listed and stay committable.
write_ignore() {
  local dir="$1"; shift
  {
    echo "# Generated by fosh-labs/skills. Synced skills/rules are not committed —"
    echo "# every new Claude Code session re-syncs them. Files not listed here are"
    echo "# project-specific and belong in git."
    echo ".gitignore"
    for e in "$@"; do echo "/$e"; done
  } > "$dir/.gitignore"
}
write_ignore "$CLAUDE_SKILLS" .managed ${INSTALLED_SKILLS[@]+"${INSTALLED_SKILLS[@]}"}
write_ignore "$CLAUDE_RULES"  ${INSTALLED_CLAUDE_RULES[@]+"${INSTALLED_CLAUDE_RULES[@]}"}
# .claude/lint/ exists only while the sync has something in it.
if [[ ${#INSTALLED_LINT[@]} -gt 0 ]]; then
  write_ignore "$CLAUDE_LINT" "${INSTALLED_LINT[@]}"
elif [[ -d "$CLAUDE_LINT" ]]; then
  rm -f "$CLAUDE_LINT/.gitignore"; rmdir "$CLAUDE_LINT" 2>/dev/null || true
fi

# MIGRATION (remove once every project synced once, 2026-12): syncs before this
# one committed the files; take them out of the index once: what this run
# installed and everything the old manifest listed (Cursor pointers, skills no
# longer installed), whose files are gone now.
UNTRACKED=0
if git -C "$PROJECT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  managed_paths=(.claude/skills/.managed .claude/skills/.gitignore .claude/rules/.gitignore)
  for name in ${INSTALLED_SKILLS[@]+"${INSTALLED_SKILLS[@]}"};             do managed_paths+=(".claude/skills/$name"); done
  for name in ${INSTALLED_CLAUDE_RULES[@]+"${INSTALLED_CLAUDE_RULES[@]}"}; do managed_paths+=(".claude/rules/$name"); done
  for path in ${PREVIOUSLY_MANAGED[@]+"${PREVIOUSLY_MANAGED[@]}"};         do managed_paths+=("$path"); done
  tracked="$(git -C "$PROJECT_DIR" ls-files -z -- "${managed_paths[@]}" 2>/dev/null | tr '\0' '\n' || true)"
  if [[ -n "$tracked" ]]; then
    UNTRACKED="$(printf '%s\n' "$tracked" | grep -c .)"
    printf '%s\n' "$tracked" | tr '\n' '\0' | xargs -0 git -C "$PROJECT_DIR" rm --cached -q --
  fi
fi

# --- session-start hook: re-sync when a Claude Code session starts --------
# The hook runs `make update_skills` quietly, with ssh that never prompts and
# gives up fast when offline, so a session never waits on it for long.
HOOK_INSTALLED=""
install_session_hook() {
  local cmd='SKILLS_QUIET=1 GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=5" make -s -C "$CLAUDE_PROJECT_DIR" update_skills'
  # The hook calls `make update_skills`, so it only makes sense where that target exists.
  if ! make -n -C "$PROJECT_DIR" update_skills >/dev/null 2>&1; then
    say "  (no \`update_skills\` target in $PROJECT_DIR/Makefile — SessionStart hook not installed)"
    return 0
  fi
  if ! command -v python3 >/dev/null 2>&1; then
    echo "  warning: python3 not found — add the SessionStart hook to $SETTINGS by hand (see the skills README)" >&2
    return 0
  fi
  # Exit codes: 0 installed, 3 a SessionStart hook running update_skills is already there,
  # 4 settings.json could not be parsed (left untouched).
  local rc=0
  python3 - "$SETTINGS" "$cmd" <<'PY' || rc=$?
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path) and os.path.getsize(path) > 0:
    try:
        with open(path) as f:
            data = json.load(f)
    except (ValueError, OSError) as e:
        print(f"  warning: {path} is not valid JSON ({e}) — add the SessionStart hook by hand (see the skills README)", file=sys.stderr)
        sys.exit(4)
if not isinstance(data, dict):
    print(f"  warning: {path} is not a JSON object — add the SessionStart hook by hand (see the skills README)", file=sys.stderr)
    sys.exit(4)
hooks = data.setdefault("hooks", {})
starts = hooks.setdefault("SessionStart", []) if isinstance(hooks, dict) else None
if not isinstance(starts, list):
    print(f"  warning: {path} has an unexpected hooks section — add the SessionStart hook by hand (see the skills README)", file=sys.stderr)
    sys.exit(4)
for entry in starts:
    for h in (entry.get("hooks", []) if isinstance(entry, dict) else []):
        if isinstance(h, dict) and "update_skills" in str(h.get("command", "")):
            sys.exit(3)   # a hand-written or earlier hook already re-syncs; leave it alone
starts.append({"matcher": "startup", "hooks": [{"type": "command", "command": cmd, "timeout": 30}]})
with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  case "$rc" in
    0) HOOK_INSTALLED=1 ;;
    3|4) ;;
    *) echo "  warning: could not update $SETTINGS (python3 exited $rc) — add the SessionStart hook by hand" >&2 ;;
  esac
}
[[ "$AUTOSYNC" == "off" ]] || install_session_hook

# --- report ---------------------------------------------------------------
AFTER="$(tree_hash)"
counts="$TYPE: ${#INSTALLED_SKILLS[@]} skills, ${#INSTALLED_CLAUDE_RULES[@]} rules"
[[ ${#INSTALLED_LINT[@]} -eq 0 ]] || counts="$counts, ${#INSTALLED_LINT[@]} lint"
if [[ -n "$QUIET" ]]; then
  if [[ "$BEFORE" == "$AFTER" ]]; then
    echo "skills: up to date ($counts)"
  else
    echo "skills: updated ($counts)"
  fi
  [[ "$UNTRACKED" == 0 ]]    || echo "skills: untracked $UNTRACKED synced files an earlier sync committed (staged as deletions) — commit that once; synced files are gitignored from now on"
  [[ -z "$CONF_CREATED" ]]   || echo "skills: created .claude/skills.conf (type $TYPE) — edit it to opt skills in or out"
  [[ -z "$HOOK_INSTALLED" ]] || echo "skills: added a SessionStart hook to .claude/settings.json — new sessions now sync on their own"
else
  echo "Installed ${counts#*: } into $PROJECT_DIR"
  echo "Manifest: $MANIFEST (synced files are gitignored; project-specific ones in the same folders are not)"
  [[ "$UNTRACKED" == 0 ]]    || echo "Untracked $UNTRACKED synced files an earlier sync committed (staged as deletions) — commit that once"
  [[ -z "$CONF_CREATED" ]]   || echo "Created $CONF (type $TYPE) — edit it to opt skills in or out"
  [[ -z "$HOOK_INSTALLED" ]] || echo "Added a SessionStart hook to $SETTINGS — new Claude Code sessions now run this sync on their own"
fi
