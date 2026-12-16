---
name: build-ticket
description: Build one ready-for-development ticket end to end in a single session — implement, /code-review, /qa, merge. Invoked explicitly as /build-ticket <ticket>; words after the ticket override a default (platforms, review effort, no merge).
argument-hint: "<ticket> [overrides] — e.g. 26.1, or 28 shared only, don't merge"
disable-model-invocation: true
---

# Build a ticket

Carry one ticket that a spec session marked ready to merged, in this session. The ticket
holds the decisions and their reasons; how to implement them is yours. Words after the
ticket override a default below: the platforms, the review effort, whether to merge.

## 1. Read

- Load the ticket with `/ticket-spec` if the project has it, else fetch the ticket and its
  flow page yourself. Read the skills the ticket lists.
- Not marked ready: stop and say so.
- Move the ticket to in progress. Edit nothing in it beyond its status; what you decide or
  change goes in the PR.
- The repo beats the ticket's code pointers, which are written before that code moves. Ask
  only when the ticket's decisions contradict the code or each other in a way that changes
  the product; decide everything else yourself and say what you decided in the PR.

## 2. Build

- Branch from the default branch. Build the whole ticket: on a KMP project, shared, iOS and
  Android. Commit per phase.
- The project's build and unit tests pass before you go on.
- Open the PR now, so CI runs while you review and test. Its title follows the `git-commit`
  subject format. Its body says what was built, what you decided where the ticket left it
  open, and where you deviated and why; keep it current as the next steps change things.

## 3. Review

Run `/code-review` at the effort you are running at, unless the invocation names one. Fix
the findings.

## 4. QA

QA runs last, on the code that will ship. Run `/qa` if the project has it, which fixes and
retests on its own; otherwise test the way the project tests, fix and retest. A fix of more
than a few lines gets `/code-review` again on that diff.

## 5. Merge

Wait for CI to be green, then squash-merge, unless the invocation says to leave the PR for
review. Move the ticket to done.

## Never

- Start another ticket, or edit any ticket beyond this one's status.
- Skip the review or QA because the change looks small.
