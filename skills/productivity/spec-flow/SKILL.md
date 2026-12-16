---
name: spec-flow
description: Run a grilling session over one product flow (a group of related screens) and write every decision into Notion tickets that an agent can build from later, without the person in the room. Invoked explicitly as /spec-flow <flow>; it never auto-triggers, so plain "grill X" still goes to /grilling. Not for a single screen about to be built right now — that's /grilling on its own.
argument-hint: "<flow or work-stream name> — e.g. Trigger, Settings"
disable-model-invocation: true
---

# Spec a flow

Interview the person about one flow until every decision an implementing agent would
otherwise have to guess is made, then write those decisions, with their reasons, into
tickets that any fresh session can build from.

Tickets carry decisions and reasoning, not implementation plans: file lists, class names
and step-by-step instructions go stale and get followed rigidly. Say what to build and
why, and let the agent read the code.

## Project pointers

Read the project's `docs/spec-sources.md` before starting; it sits outside this skill's
folder because the skill sync would wipe it there. If there is none, ask for what is
missing and write it, so the next session does not ask again. It needs at least:

| Entry | Holds |
|---|---|
| Boards | each ticket board's data source, its properties, and how "ready" is marked there (a checkbox on one board, a Status option on another) |
| Flow pages | where each flow's decisions live, and which of them carry a ticket list |
| Design | where the committed design export is and how to read the actual screens |
| Backend | where the code is and its reading order (handlers, validation, store, migrations) |
| Process page | the page phase 5 appends to, if the project keeps one |
| Skills implementing agents load | the list a ticket's Skills to load section draws from; skills only, since path-scoped rules apply on their own |
| Conventions | ticket title format, numbering, deferred prefixes |

## 1. Read, in this order

Do not ask for what is written down: the person may answer from memory and contradict it.

1. The project's docs: the flow's work-stream page, then everything it references (API
   design pages, architecture, message templates, privacy policy). They hold product
   decisions the wireframes do not show.
2. The backend: handlers, validation and DB constraints, not only the swagger, which
   usually lacks required/nullable information. Note every status code and error code
   the flow can hit.
3. The design: the committed wireframe export. Read the screen components, not only the
   artboard labels: copy, controls and layout live there.
4. The code: what exists, what is stubbed with a `TODO`, what the models already carry,
   where the flow's entry points are. Check open PRs against the flow too: a screen may
   already be built on a branch.

Keep a running drift list as you read: claims in one source that the others contradict,
and things the design promises that nothing implements.

## 2. Open with the state of play

Before the first question, tell the person what you found, in three parts. Never skip
it: they need to know what is pinned before they trust what you are not asking about.

- Pinned: what the backend or design already fixes, so you will not ask about it.
- Drifted: the contradictions on the drift list.
- Gaps: the decisions nothing covers yet.

Then ask the first question: the decision that the most other decisions depend on,
usually a data-model question, not a screen one.

## 3. Grill

- One question per message. It carries the options, lettered so the answer can be a
  single letter, your recommendation and why, and the strongest argument against your
  recommendation.
- Look up what the codebase or the backend can answer; that is not a question for the
  person.
- Push back when an answer would silently lose user data, make a claim on screen that is
  not true, or fail toward the dangerous side in a safety-relevant flow: say so plainly
  and ask again. Take the second answer as final.
- When a question turns out to be bigger than a question, such as a UI choice that is
  really a model choice (how recipients are stored, what a permission denial does to
  persisted state), set the interview aside, lay out the models side by side with their
  failure modes, recommend one, and only then return to it.
- Flag what you find as you go, in a line or two, and keep moving. Anything already
  written and marked ready that this session has invalidated goes at the top of that
  list and is fixed before the session ends.

## 4. Sweep the tail

When the interesting decisions run out, typically with a third of them left, stop asking
one at a time. List what is left, usually five to eight small things, each with a proposed
default, in one message, and ask for "all defaults" or the ones to discuss.

## 5. Write

Read `ticket-bodies.md` beside this file first: it holds the body of a ticket, a deferred
ticket and a change-request ticket, and which board a change request goes on. Then confirm
the whole set of writes (creates, renames, rewrites, deferrals) in one message before
making any, and make them all.

- Each ticket is self-contained: someone with the ticket, the codebase and the project
  docs needs nothing from this session.
- Check open PRs and recent branches before writing a ticket for work that may exist.
- Query a board before creating a ticket on it, so you do not duplicate one that exists.
- A deliberate divergence from the design is argued on the ticket, so an implementing
  agent does not fix it back.
- A screen never claims more than the system does (a retention period nobody enforces, a
  live location nobody sends): correct the copy and raise the real feature separately.
- A change to a domain type used across flows can invalidate a ready ticket elsewhere.
  Check before marking a ticket ready, and re-check the tickets that share a model with
  what this session changed.
- A ticket that must land between existing ones gets a decimal number (`11.1`, `11.2`);
  numbers already done never shift, because commits and PRs reference them.
- A deferred ticket carries a prefix, so deferred tickets sort together and read as
  deferred at a glance. It records what deferring buys, what picking it up would cost
  and, the part that is expensive to rediscover, which other decisions it reopens.
- Everything on the drift list that this flow's tickets do not themselves fix (a wireframe
  that needs an edit, a policy naming the wrong thing, a backend gap) gets a change-request
  ticket on the board that owns the fix, not the board you happen to be on.
- Update the work-stream page to point at the tickets and to record what the session
  changed about the flow's shape; a page that still describes the pre-session design
  contradicts the tickets beside it.
- The process page, if the project has one, gets a line on what this session found about
  the workflow itself.
