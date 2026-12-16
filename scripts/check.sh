#!/usr/bin/env bash
#
# check.sh — lint this repo so a change cannot silently break the sync.
#
#   make check          (run it before committing; nothing on GitHub runs it)
#
# Fails when:
#   * a category folder under skills/, rules/ or lint/ is mapped to no type in
#     project-types.conf (it would never be installed anywhere)
#   * project-types.conf names a category that does not exist on disk
#   * a SKILL.md lacks `name:` / `description:` frontmatter, its `name:` differs
#     from its folder, or it carries `paths:` (a convention belongs in rules/)
#   * a rule has `paths:` that is not a YAML list inside a closed frontmatter block
#   * a rule is over 60 lines (the whole file) or a skill body over 120 (SKILL.md
#     without its frontmatter): the budgets of the `skill-authoring` rule
#   * a SwiftLint config under lint/ makes SwiftLint complain (checked when swiftlint
#     is installed)
#   * the sync fails for any type (run once per type into a throwaway folder), or
#     installs a skill without a file of its folder (a skill ships whole, side files
#     included)
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR" || exit 1
TYPES_CONF="project-types.conf"
problems=0
fail() { echo "FAIL: $*"; problems=$((problems + 1)); }

# --- categories: disk vs conf ----------------------------------------------
# A category is a folder that directly holds skill folders (skills/), rule files
# (rules/) or lint configs (lint/). The sync globs skills/<cat>/*/SKILL.md,
# rules/<cat>/*.md and lint/<cat>/*.
disk_categories() {
  { find skills -mindepth 2 -name SKILL.md | sed -E 's|^skills/||; s|/[^/]+/SKILL\.md$||'
    find rules -mindepth 2 -name '*.md' | sed -E 's|^rules/||; s|/[^/]+\.md$||'
    { find lint -mindepth 2 -type f 2>/dev/null || true; } | sed -E 's|^lint/||; s|/[^/]+$||'
  } | LC_ALL=C sort -u
}
conf_categories() {
  grep -vE '^[[:space:]]*#|^[[:space:]]*$' "$TYPES_CONF" | sed -E 's/^[^:]*:[[:space:]]*//' | tr ' ' '\n' \
    | grep -v '^$' | LC_ALL=C sort -u
}
types() { grep -vE '^[[:space:]]*#|^[[:space:]]*$' "$TYPES_CONF" | sed -E 's/:.*//' | tr -d ' '; }

[[ -f "$TYPES_CONF" ]] || { fail "missing $TYPES_CONF"; echo "$problems problem(s)"; exit 1; }
[[ -n "$(types)" ]] || fail "$TYPES_CONF defines no types"

for cat in $(disk_categories); do
  conf_categories | grep -qx "$cat" \
    || fail "category '$cat' exists on disk but no type in $TYPES_CONF maps it — it would never be installed"
done
for cat in $(conf_categories); do
  [[ -d "skills/$cat" || -d "rules/$cat" || -d "lint/$cat" ]] \
    || fail "$TYPES_CONF maps category '$cat' but none of skills/$cat, rules/$cat, lint/$cat exists"
done

# --- frontmatter -------------------------------------------------------------
# Field values of the FIRST frontmatter block only (a block starts on line 1).
fm_field() {
  awk -v key="$2" '
    NR==1 && !/^---[[:space:]]*$/ { exit }
    NR==1 { next }
    /^---[[:space:]]*$/ { exit }
    index($0, key ":") == 1 { v=$0; sub("^" key ":[[:space:]]*", "", v); print v; exit }
  ' "$1"
}
get_globs() {
  awk '
    NR==1 && /^---[[:space:]]*$/ { fm=1; next }
    fm && /^---[[:space:]]*$/    { exit }
    fm && /^paths:[[:space:]]*\[.*\][[:space:]]*$/ { g="x"; exit }   # inline list: paths: ["a"]
    fm && /^paths:[[:space:]]*$/ { inp=1; next }
    inp && /^[[:space:]]+-/ { g=g "x"; next }
    inp && /^[^[:space:]]/ { exit }
    END { print g }
  ' "$1"
}

while IFS= read -r skill_md; do
  dir="$(basename "$(dirname "$skill_md")")"
  name="$(fm_field "$skill_md" name)"
  desc="$(fm_field "$skill_md" description)"
  [[ -n "$name" ]] || fail "$skill_md: no \`name:\` in frontmatter"
  [[ -n "$desc" ]] || fail "$skill_md: no \`description:\` in frontmatter"
  [[ -z "$name" || "$name" == "$dir" ]] || fail "$skill_md: name '$name' differs from folder '$dir'"
  ! grep -q '^paths:' "$skill_md" || fail "$skill_md: has \`paths:\` — a convention that applies on its own belongs in rules/"
done < <(find skills -mindepth 2 -name SKILL.md | LC_ALL=C sort)

while IFS= read -r rule_md; do
  if grep -q '^paths:' "$rule_md" && [[ -z "$(get_globs "$rule_md")" ]]; then
    fail "$rule_md: \`paths:\` must be a YAML list inside a frontmatter block that starts on line 1 and is closed"
  fi
done < <(find rules -mindepth 2 -name '*.md' | LC_ALL=C sort)

# --- line budgets --------------------------------------------------------------
# The `skill-authoring` rule: a rule up to 60 lines counting the whole file, a skill
# body up to 120. A skill's side files are reference material and have no budget.
RULE_BUDGET=60
SKILL_BUDGET=120
while IFS= read -r rule_md; do
  n="$(awk 'END { print NR }' "$rule_md")"
  (( n <= RULE_BUDGET )) || fail "$rule_md: $n lines, over the $RULE_BUDGET-line rule budget"
done < <(find rules -mindepth 2 -name '*.md' | LC_ALL=C sort)
while IFS= read -r skill_md; do
  # Body = everything after the frontmatter block that starts on line 1.
  # An unclosed block would count as an empty body, so it is a failure of its own.
  n="$(awk 'NR==1 && /^---[[:space:]]*$/ { fm=1; next } fm==1 && /^---[[:space:]]*$/ { fm=2; next } fm!=1 { n++ } END { print (fm==1) ? -1 : n+0 }' "$skill_md")"
  if (( n < 0 )); then
    fail "$skill_md: the frontmatter block is never closed"
  elif (( n > SKILL_BUDGET )); then
    fail "$skill_md: body is $n lines, over the $SKILL_BUDGET-line skill budget"
  fi
done < <(find skills -mindepth 2 -name SKILL.md | LC_ALL=C sort)

# --- lint configs --------------------------------------------------------------
# SwiftLint reports a config problem (bad YAML, an unknown rule or option, options for
# a rule that is not enabled) on stderr and still exits 0. A clean sample prints
# nothing, so any stderr output or a non-zero exit fails the check.
if command -v swiftlint >/dev/null 2>&1; then
  while IFS= read -r config; do
    tmp="$(mktemp -d)"
    printf 'let value = 1\n' > "$tmp/Sample.swift"
    rc=0
    err="$(swiftlint lint --quiet --config "$config" "$tmp" 2>&1 >/dev/null)" || rc=$?
    if [[ -n "$err" || "$rc" != 0 ]]; then
      fail "$config does not load cleanly in SwiftLint (exit $rc):"$'\n'"$err"
    else
      echo "ok: $config loads in $(swiftlint version)"
    fi
    rm -rf "$tmp"
  done < <(find lint -type f -name 'swiftlint*.yml' 2>/dev/null | LC_ALL=C sort)
else
  echo "skip: swiftlint not installed — lint configs not loaded"
fi

# --- the sync itself ---------------------------------------------------------
for t in $(types); do
  tmp="$(mktemp -d)"
  cp Makefile.template "$tmp/Makefile"   # a real project has the target, so the hook install runs too
  if out="$(bash scripts/update-skills.sh --quiet --type "$t" --project "$tmp" </dev/null 2>&1)"; then
    skills_n="$(find "$tmp/.claude/skills" -name SKILL.md | wc -l | tr -d ' ')"
    rules_n="$(find "$tmp/.claude/rules" -name '*.md' | wc -l | tr -d ' ')"
    lint_n="$({ find "$tmp/.claude/lint" -type f ! -name .gitignore 2>/dev/null || true; } | wc -l | tr -d ' ')"
    echo "ok: type $t -> $skills_n skills, $rules_n rules, $lint_n lint"
    while IFS= read -r skill_md; do
      src="$(dirname "$skill_md")"; name="$(basename "$src")"
      grep -qx "skill:$name" "$tmp/.claude/skills/.managed" || continue   # not in this type
      while IFS= read -r rel; do
        [[ -f "$tmp/.claude/skills/$name/$rel" ]] || fail "type $t: skill $name was installed without $rel"
      done < <(cd "$src" && find -L . \( -name '.*' ! -name . \) -prune -o -type f -print | sed 's|^\./||')
    done < <(find skills -mindepth 2 -name SKILL.md | LC_ALL=C sort)
    [[ "$out" != *warning* ]] || fail "sync for type $t printed warnings:"$'\n'"$out"
  else
    fail "sync for type $t failed:"$'\n'"$out"
  fi
  rm -rf "$tmp"
done

if [[ $problems -eq 0 ]]; then
  echo "check: all good"
else
  echo "check: $problems problem(s)"
  exit 1
fi
