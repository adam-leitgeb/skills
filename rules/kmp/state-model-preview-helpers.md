---
paths:
  - "**/*State.kt"
  - "**/*+Preview.kt"
  - "**/*ViewModel.kt"
---

# Preview helpers for state models

Every presentation state model a view renders (a screen's `UiState`, a row, tile or header
state) has zero-argument preview factories, and no view preview builds state by hand: a bare
`UiState(...)` breaks on every added field and does not exist for a sealed state. How a preview
calls them is `kmp-swiftui-bridge` for SwiftUI and `android-compose-patterns` for Compose.

| Factory | Returns | For |
|---|---|---|
| `previewSingle()` | one representative instance | every state model |
| `previewList()` | varied instances: edge cases, long text, empty collections | a model the UI renders as a collection, never a screen `UiState` |
| `preview{Variant}()` | a named variant: `previewSending()`, `previewError()`, `previewLongTitle()` | each screen mode or edge case |

```kotlin
data class ResultTileState(val title: String, val value: String) {
    companion object
}

// ResultTileState+Preview.kt
fun ResultTileState.Companion.previewSingle(): ResultTileState =
    ResultTileState(title = "Correct", value = "25")

fun ResultTileState.Companion.previewList(): List<ResultTileState> = listOf(
    previewSingle(),
    ResultTileState(title = "Skipped because the time ran out", value = "0"),
)
```

- A factory takes no parameters: Kotlin default arguments do not survive the Swift export, so a
  parameter becomes a required argument there. A variant is another factory. Defaults on the
  model's own constructor stay.
- The factories are extensions on the model's `companion object`, which the model declares even
  when empty, in `{Model}+Preview.kt` beside the model: same package, same folder.
- A `UiState` nested in `{FeatureName}ViewModel` gets `{FeatureName}UiState+Preview.kt` in the
  presentation package, with factories on `{FeatureName}ViewModel.UiState.Companion`.
- A sealed `UiState` declares the companion on the sealed base, since a `data object` variant
  cannot have one, and each factory returns its concrete variant:
  `fun UiState.Companion.previewContent(): UiState.Content`.
- A factory passes literal copy for the strings the view shows, an exception to
  `ui-conventions`: a preview renders a localized default as the raw key (`kmp-viewmodel-state`).
- When a property of a state model is added, removed or renamed, update in the same change, never
  as a follow-up: every factory in its `+Preview` file, giving a new field with no sensible
  default a representative value, and every inline `#Preview` or `@Preview` that still builds a
  row or tile state directly.
- A model's older `mock()` or `mockList()` helpers migrate only when the change already edits
  that model's preview helpers: rename them to `previewSingle()` and `previewList()`, move them
  into `{Model}+Preview.kt`, drop their parameters and update the SwiftUI and Compose call sites.
