---
paths:
  - "**/*ViewModel.kt"
  - "**/*UiState.kt"
  - "**/*State.kt"
  - "**/*ViewModel.swift"
---

# ViewModel state

The platform's binding (Kotlin: `kmp-viewmodel-state`, plain Swift: `ios-viewmodel-state`)
gives the types and syntax. Failure types are `clean-architecture`.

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
- An action that needs content narrows the state to it and returns if the screen moved on.
- A variant should have been a status when two variants declare nearly the same
  fields or the base grows properties they share.
- A status should have been a variant when fields are null until a load finishes
  and the UI checks them to decide what to draw.

## One status, derived presentation

- One lifecycle is one status (idle, in flight, done, failed). Never parallel
  booleans, a stored flag inside a sub-state, or a private property mirroring
  state: every action would have to keep them consistent by hand.
- State stores loaded data, what the user typed or chose, and the status. Everything
  else the UI shows (enabled, loading, a button's sub-state, a formatted value) is
  computed from them, apart from what the binding says to store.
- Avoid a helper that rebuilds a sub-state from defaulted parameters: it silently
  clears whatever the caller forgot to pass. Derive from the status.

## Writing the status, mapping errors

- An input change is one assignment: the input and the status that follows from it.
- Set the in-flight status synchronously in the action, before the async work
  starts. The action's guard is then the derived enabled state, with no extra flag.
- One assignment per outcome; never re-read state to decide whether to undo a write. The one
  read is cleanup: a status still in flight at the end (a dropped stale result) goes back to idle.
- Cancelled work writes nothing, cleanup included: the action that cancels it writes the next
  status, also when it starts nothing new, and a late cleanup would reset that.
- A dismiss action returns unless its failure is still the status: an alert button also
  fires the dismiss, and an unguarded one clobbers a retry in flight.
- When input can change mid-flight, compare the result against the current input before
  applying it, and decide per outcome what stale means. A failure about input the user
  already replaced can be dropped. A side effect that already happened (a message sent, a
  payment taken) is still recorded, or the user can trigger it again.
- The error-to-message mapping is a named function in the feature's presentation,
  not a private ViewModel method: a second screen reuses it and it is tested alone.
