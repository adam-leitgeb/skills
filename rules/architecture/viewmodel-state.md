---
paths:
  - "**/*ViewModel.kt"
  - "**/*UiState.kt"
  - "**/*State.kt"
---

# ViewModel state

The platform's binding (Kotlin: `kmp-viewmodel-state`) gives the types and syntax.
Failure types are `clean-architecture`.

## Variant or status

For each condition ask: while it is true, can the user still see and use the content?

| Answer | Shape | Conditions |
|---|---|---|
| no | its own variant of the screen state | loading, load failed, nothing to show (`Empty`) |
| yes | a status field on the content state | submit in flight, submit failed with the form still shown |

- On an existing state ask instead: would some fields be meaningless in this
  condition? Then it is a variant; if only affordances change, a status.
- Most non-trivial screens need both: the content variant carries the status. A
  screen with no exclusive rendering keeps one flat state with the status on it.
- An action that needs content narrows the state to the content variant and returns
  when the screen has moved on.
- A variant should have been a status when the base grows shared properties or two
  variants declare nearly the same fields.
- A status should have been a variant when fields are null until a load finishes
  and the UI checks them to decide what to draw.

## One status, derived presentation

- One lifecycle is one status (idle, in flight, done, failed). Never parallel
  booleans, a stored flag inside a sub-state, or a private property mirroring
  state: every action would have to keep them consistent by hand.
- State stores loaded data, what the user typed or chose, and the status.
  Affordances (enabled, loading, a button's sub-state) are computed from them.
- Avoid a helper that rebuilds a sub-state from defaulted parameters: it silently
  clears whatever the caller forgot to pass. Derive from the status.

## Writing the status, mapping errors

- An action is one assignment: an input change sets the input and the status that
  follows from it together.
- Set the in-flight status synchronously in the action, before the async work
  starts. The action's guard is then the derived enabled state, with no extra flag.
- One assignment per outcome; never re-read state to decide whether to undo a
  write. The one read is cleanup: a status still in flight at the end (a stale
  result, a cancellation) had no outcome written and goes back to idle.
- The cancellation handler writes nothing and returns: the ViewModel is going away.
- When input can change mid-flight, compare the result against the current input
  before applying it, and decide per outcome what stale means. A failure about
  input the user already replaced can be dropped. A side effect that already
  happened (a message sent, a payment taken) is still recorded, or the user can
  trigger it again.
- The error-to-message mapping is a named function in the feature's presentation,
  not a private ViewModel method: a second screen reuses it and it is tested alone.
