---
name: write-skill
description: Write a new skill or rule, or distill an existing one into fewer lines without changing what it makes the model do. Use when creating, rewriting or shortening a SKILL.md or a rule file.
argument-hint: "<path to distill> | new <what it should cover>"
---

# Write or distill a skill or rule

Read `.claude/rules/skill-authoring.md` first; it is the standard, this skill the
procedure. If the project lacks it, it was left out in `.claude/skills.conf`: ask
the user to include it.

A skill or rule listed in `.claude/skills/.managed` is a synced copy that the next
sync overwrites: change its source in the skills repo instead.

## New

1. Settle what it covers and whether it must hold unasked (rule) or is invoked
   (skill). Resolve open choices the way `/grilling` does.
2. Write it, then list its decisions, one line each, for the user to check.

## Distill

1. Inventory the current file's decisions: every instruction that changes
   behavior, numbered, one line each. Include implied ones, such as a convention
   an example shows but the prose never states.
2. Rewrite it to the standard.
3. Report the inventory as a table: decision, outcome (kept / merged into #n /
   dropped), and for each drop one reason:
   - default: any model that loads the file, subagents included, does it unprompted
   - elsewhere: owned by `<file>`
   - history: describes the past, not what to do now
   - rationale: why the file exists; it goes in the PR

   Flag a decision you are unsure about instead of dropping it.
4. Give a fresh subagent both versions, not your inventory, and ask in which
   situations they would make the model act differently. Fix or report each
   difference.
5. Give the line counts before and after.

The user reviews the inventory, not the prose.
