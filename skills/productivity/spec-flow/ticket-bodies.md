# Ticket bodies

Read by `spec-flow` in phase 5. Skip a section only when there is nothing to say in it.

## Ticket

```markdown
<One or two sentences: what this ticket delivers, which screens, where it's reached from.>

## Scope
- <bullets: the concrete things this ticket builds>

## Out of scope
- <what an implementer might reasonably think is included, and isn't — with the ticket that owns it>

## Decisions
**<Decision, as a short declarative sentence.>**
<Why. Then what was considered and rejected, and why. One paragraph each; two if the
rejected option is the one an agent would reach for by default.>

**<Next decision.>**
...

## Screens
<What's drawn, by wireframe id, in enough words that the agent knows what to look for.
Note any deliberate divergence from the wireframe here, with a pointer to the decision.>

## API contract
- <endpoint → status codes and error codes the client must handle>
- <payload rules that constrain the UI: length caps, required fields, enum values>

## Agreed defaults
- <the tail-sweep decisions, one line each, with a clause of reasoning where it isn't obvious>

## Skills to load
<from the pointer file's list — only the ones this ticket needs>

## Notes
- <dependencies on other tickets, by number>
- <entry points in code: the `TODO` this replaces, the scene that pushes it>
- <anything true that an agent might report as a bug>
```

- A decision says why the rejected option is wrong: it is often the one the agent would
  have reached for. An agent that reads "recipients resolve to all contacts" may still
  build per-action selection; one that reads why it was rejected, and what the V2 design
  is, will not.
- Out of scope names the owner: "Ticket 12.1 owns the form", not "not this ticket", which
  invites the agent to do it anyway when it seems small.
- API contract is facts, not prose: status codes, error codes, caps, enums. The agent
  reads the backend anyway; this section says which parts matter for this screen.
- Notes pre-empt false bug reports: if renaming an action does not rewrite history, and
  that is correct, say so, or it comes back as a finding.

## Deferred ticket

Prefix the title (`[Deferred]`, `[V2]`), so deferred tickets sort together and read as deferred
at a glance. What it reopens is the part that is expensive to rediscover.

```markdown
**Deferred** until <what unblocks it>.

## Why deferred
<The reasoning, in full. Someone will want to reopen this; give them the argument they'd
have to reconstruct.>

## What it would cost
<Platform work, store review, permissions — the parts that aren't obvious from the title.>

## What it reopens
<Other decisions that were made assuming this stays deferred.>

## Unblocked by
<Ticket names, on whichever board.>
```

## Change-request ticket

For drift found while reading: wrong copy in a wireframe, a policy naming the wrong
processor, a backend claim that is false. Short:

```markdown
<What's wrong, where, and how it was noticed.>

## Change
- <the specific edit>

## Leave alone
- <the nearby thing that looks wrong but is deliberate, with why>
```

The board that owns the fix: a wireframe edit is a Design ticket on the mobile board, a
backend behaviour is a Backend ticket, a published document is Legal or Content.
