---
paths:
  - "**/*ViewModel.kt"
  - "**/*UiState.kt"
  - "**/*State.kt"
---

# KMP ViewModel state

Kotlin binding of `viewmodel-state`, which owns the state shape and how a status is written.
`SubmitStatus`, `ButtonState`, `RowState`, `FeatureStrings` stand for the project's own types.

```kotlin
sealed class UiState : ViewModelState {
    data object Loading : UiState()
    data class Error(val model: ErrorStateModel) : UiState()
    data class Empty(val model: EmptyStateModel) : UiState()
    data class Content(
        val submitTitle: String = FeatureStrings.submit(),
        val rows: List<RowState> = emptyList(),
        val status: SubmitStatus = SubmitStatus.Idle,
        val onSubmitTap: () -> Unit = {},
    ) : UiState() {
        val submitButton: ButtonState get() = ButtonState(
            title = submitTitle, isLoading = status is SubmitStatus.Submitting, onTap = onSubmitTap,
            isEnabled = status !is SubmitStatus.Submitting && status !is SubmitStatus.Submitted,
        )
    }
    companion object
}
sealed class SubmitStatus {
    data object Idle : SubmitStatus()
    data object Submitting : SubmitStatus()
    data object Submitted : SubmitStatus()
    data class Failed(val message: String, val isInputInvalid: Boolean) : SubmitStatus()
}
```

- The nested type is `UiState`, never `State`: Swift's importer stopped resolving a
  ViewModel-nested `State` in Xcode 26.6, and the iOS app no longer built.
- A status type is top level in the presentation package, where Swift sees
  `SubmitStatus.Failed`. The Obj-C export keeps one level of nesting
  (`{FeatureName}ViewModel.UiState`) and flattens deeper names; a sealed interface's
  members flatten at any depth (`TemplateAppSceneInitial`).
- Callbacks are state fields, wired once in `init` and passed into derived sub-states.
- Copy the UI shows is a stored field with a localized default, also when a derived
  sub-state uses it. Previews never load the string map, so copy resolved in a getter
  renders as the raw key and no `+Preview` factory can override it; a getter may resolve
  copy only for a field no preview renders (load ordering: `localization-kmp`).
- Narrow with `val content = state as? UiState.Content ?: return`, update with
  `state = content.copy(...)`.
- New use cases return a failure instead of throwing it: Kotlin has no checked exceptions,
  so a thrown taxonomy is invisible at the call site. The type is `sealed class
  DomainResult<out T, out E>` with `Success<out T>(val data: T)` and `Failure<out E>(val
  error: E)`; the ViewModel maps it in one `when`, with no `try`. Existing throwing use
  cases are fine; migrate only with a reason.
- Around a call that can throw, catch `CancellationException` before any broad `catch` and
  `return@launch`; the reset of a status still in flight goes in `finally`.
- The error mapping is `fun SubmitError.toMessage(): String` in `presentation/SubmitError+Message.kt`.
