---
paths:
  - "**/*.swift"
---

# KMP SwiftUI bridge

The screen structure itself is `swiftui-patterns`; the Kotlin side of the state is
`kmp-viewmodel-state`.

```swift
import KMPObservableViewModelSwiftUI
import Shared
import SwiftUI

struct FeatureView: View {
    @StateViewModel var viewModel: FeatureViewModel = KoinDependencies().featureViewModel

    var body: some View {
        Content(state: viewModel.state)
            .onAppear(perform: viewModel.onAppear)
            .handleNavigation(viewModel)
    }
}

private struct Content: View {
    let state: FeatureViewModel.UiState

    var body: some View { … }
}

#Preview {
    Content(state: .companion.previewSingle())
}
```

- `KoinDependencies().featureViewModel` is a property declared in the shared module's
  `iosMain` `KoinDependencies.kt`; a ViewModel without one cannot be injected.
- `.onAppear(perform: viewModel.onAppear)` when the ViewModel declares `onAppear()`.
- `.handleNavigation(viewModel)` only for a `NavigationViewModel`, which emits
  `NavigationState`s that the modifier performs; a `BaseViewModel` screen gets no
  navigation modifier.
- Callbacks are closure fields on the shared `UiState` (`state.onSendTap`), so `Content`
  takes only `state`. Only an older screen whose state has none passes closures.
- A two-way input binds a state value to its action:
  `text: Binding(get: { state.email }, set: state.onEmailChanged)`.
- A screen-blocking error's `errorAlert` is derived on the shared state, typed with the
  shared design library's alert state and built from stored copy and state callbacks.
  `Content` attaches it through the project's alert extension, so a preview shows it,
  as in `.alert(state.errorAlert, onClose: state.onDismissErrorTap)`.
- A preview builds state through the shared `+Preview` factories (`state-model-preview-helpers`),
  never `UiState(...)`, which breaks on every added field and does not exist for a sealed state.
  It calls them with leading-dot inference, `.companion.previewError()`, and names the type only
  where inference cannot reach: `ForEach(RowState.companion.previewList(), id: \.id) { … }`.
- A sealed `UiState`'s variants arrive as `FeatureViewModel.UiStateContent`. A sealed
  interface's members flatten fully (`NavigationStateNone`). Match either with
  `case let content as FeatureViewModel.UiStateContent` or `case is`.
- The app root is `iosApp/iosApp/`. A feature is `Features/{FeatureName}/{FeatureName}View.swift`.
  A new shared component goes in `Library/Design/`, beside `Library/Navigation` and
  `Library/Koin`.
