---
paths:
  - "**/*State.kt"
  - "**/*+Preview.kt"
  - "**/*ViewModel.kt"
---

# Preview Helpers for State Models

Every presentation **State model** (the immutable `data class`es a SwiftUI or Compose
view renders: a screen's `UiState`, row/tile/header states) gets zero-argument
preview factories in a sibling `+Preview` file, so previews never hand-build state:

- `previewSingle()` — one representative instance
- `previewList()` — varied instances (edge cases, long text, empty collections), for
  models the UI renders as a collection only
- `preview{Variant}()` — a named variant per screen mode or edge case
  (`previewSending()`, `previewError()`, `previewLongTitle()`)

## Hard rules

1. **No parameters, ever.** Kotlin default arguments do not survive the Swift export,
   so a parameter becomes a required argument there. A variant is another zero-arg
   helper. (Defaulted constructor parameters on the model itself,
   `val title: String = FeatureStrings.title()`, are the convention and stay.)
2. **Separate file**: `ResultTileState.kt` has `ResultTileState+Preview.kt` beside
   it, same package and directory. A `UiState` nested in `{FeatureName}ViewModel`
   gets `{FeatureName}UiState+Preview.kt` in the presentation package, with helpers
   on `{FeatureName}ViewModel.UiState.Companion`.
3. **The model declares `companion object`** (empty is fine): helpers are extensions
   on it, `fun ResultTileState.Companion.previewSingle()`. For a sealed `UiState`
   the companion sits on the sealed base, since `data object` variants cannot have
   one, and each factory returns a concrete variant
   (`fun UiState.Companion.previewContent(): UiState.Content`).
4. A screen `UiState` is never a list: `previewSingle()` plus named variants, no
   `previewList()`. Row/tile/item states get both.

## Template

```kotlin
package {package}.features.result.presentation   // {package}: the project's own root

fun ResultTileState.Companion.previewSingle(): ResultTileState = ResultTileState(
    title = "Correct", value = "25", icon = AppIcon.Result.CHECKMARK, tint = ThemeColors.green400,
)

fun ResultTileState.Companion.previewList(): List<ResultTileState> = listOf(
    ResultTileState(title = "Correct",   value = "48", icon = AppIcon.Result.CHECKMARK, tint = ThemeColors.green400),
    ResultTileState(title = "Incorrect", value = "2",  icon = AppIcon.Result.MISTAKE_X, tint = ThemeColors.red200),
    ResultTileState(title = "Skipped",   value = "0",  icon = AppIcon.Result.SKIPPED,   tint = ThemeColors.textTertiary),
)
```

```kotlin
data class ResultTileState(val title: String, val value: String, val icon: AppIcon, val tint: ColorId) {
    companion object
}
```

## Consuming

SwiftUI calls through `.companion` with leading-dot inference, so the type name never
appears and the preview survives a rename; spell the type out only where inference
cannot reach (a `ForEach` source). Compose imports the extension and calls it on the
companion.

```swift
#Preview { ResultTile(state: .companion.previewSingle()) }
#Preview("List") {
    ForEach(ResultTileState.companion.previewList(), id: \.title) { ResultTile(state: $0) }
}
```

```kotlin
import {package}.features.result.presentation.previewSingle

@Preview(showBackground = true)
@Composable
private fun ResultTilePreview() { ResultTile(state = ResultTileState.previewSingle()) }
```

## Keep previews in sync with the model

A view preview never builds a bare `UiState(...)`: a sealed `UiState` has no callable
constructor, and a growing one breaks the preview on every added field. Screen state
reaches previews only through its factories.

When a property on a State model is added, removed or renamed, update **in the same
change**, never as a follow-up:

1. every `previewSingle()` / `previewList()` / variant in its `+Preview` file, which
   construct the model directly and will not compile otherwise; a new field with no
   sensible default gets a representative stub;
2. any inline `#Preview` / `@Preview` that still constructs a row or tile state
   directly. Screen `UiState` is covered by item 1.

## Migrating older `mock()` helpers

When touching a file with `mock()` / `mockList()`: rename to `previewSingle()` /
`previewList()`, move them into `{ModelName}+Preview.kt`, drop any parameters, and
update the SwiftUI/Compose call sites.
