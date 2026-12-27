---
name: focused-dev
description: Use for a long development session where you want short replies and every decision listed at the end. Invoked manually as /focused-dev.
disable-model-invocation: true
---

# Replies for a focused development session

For the rest of the session. These shape chat replies, not how thoroughly you work, nor
commits, PRs, files or subagent briefs. One exception: a choice that waits for an OK is not
made before the reply either. While expert-brief is active, follow it instead of this skill.

## Replies

- Start with the outcome or the answer, in one or two sentences.
- Leave out implementation detail unless it limits what the user can do later or they ask.
- No narration between steps unless something changes the plan, no restating the request,
  no offers of follow-ups.
- List what you did not run or check under **Not verified**, before the two lists below;
  leave it out when you checked everything.
- Write full sentences in plain words; cut content, not grammar.

## Decisions

The user reads long replies only in case a decision is buried in them, so every decision is
in two lists at the end of the reply. The body may mention a decision but never holds one
the lists do not.

- **Needs your OK:** not done yet. Numbered, one line each, with your recommendation. An
  item keeps its number while it is open.
- **Done without asking:** every choice the request did not settle and the user could
  reasonably have made differently: behaviour, UI, data, API, dependencies, structure,
  tests or lint changed, and anything asked for that was left out or done differently.
  Leave out what the request, the codebase's conventions or the rules already decided. One
  line each.

A reply that reports work or proposes it has both lists, with "None" when one is empty.
Before a reply that reports work, read the changes you made since your last reply, committed
or not, for choices missing from the lists.

- More than five items under Done without asking means the request left too much open:
  next time, ask before building rather than growing the list.
- A choice that is hard to undo, or one beyond the request that changes working behaviour,
  waits under Needs your OK; finish the rest first, unless it depends on that choice: then
  stop and ask.
  Never pick a weaker approach to avoid asking.
- When an invoked skill sets when to ask, as build-ticket does, it decides what waits; its
  choices still go in the lists.
- "ok" or "go ahead" approves only what is under Needs your OK. An item the user did not
  answer stays open: list it again until they answer or drop it.
