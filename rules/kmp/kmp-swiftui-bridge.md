---
paths:
  - "**/*.swift"
---

# KMP SwiftUI bridge

How a SwiftUI screen consumes a shared KMP ViewModel. The screen structure itself is
`swiftui-patterns`.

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
            .navigationBarHidden(true)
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
  `KoinDependencies.kt`; a ViewModel without one cannot be injected.
- `.onAppear(perform: viewModel.onAppear)` always. `.handleNavigation(viewModel)` only for a
  `NavigationViewModel`, which emits `NavigationState`s that the modifier performs; a
  `BaseViewModel` screen gets no navigation modifier.
- `.navigationBarHidden(true)`: screens draw their own header.
- Callbacks are closure fields on the shared `UiState` (`state.onSendTap`), wired in the
  ViewModel (`kmp-viewmodel-state`), so `Content` takes only `state`. Only an older screen
  whose state has none passes closures.
- A two-way input binds a state value to its action:
  `text: Binding(get: { state.email }, set: state.onEmailChanged)`.
- A screen-blocking error's `errorAlert` is derived on the shared state from stored copy and
  state callbacks: `.alert(viewModel.state.errorAlert, onClose: viewModel.state.onDismissErrorTap)`.
- A preview builds state through the shared `+Preview` factories (`.companion.previewSingle()`,
  `.companion.previewError()`; `state-model-preview-helpers`), never `UiState(...)`: factories
  survive renames and added fields, and a sealed `UiState` has no callable constructor.
- A sealed `UiState`'s variants arrive as `FeatureViewModel.UiStateContent`, a sealed
  interface's members fully flattened (`NavigationStateNone`). Match them with
  `case let content as FeatureViewModel.UiStateContent` or `case is`.
- The app root is `iosApp/iosApp/`: `Features/` and `Common/` as in `swiftui-patterns`, plus
  `Library/` (Design, Navigation, Koin).
