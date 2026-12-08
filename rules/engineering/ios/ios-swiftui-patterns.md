---
paths:
  - "**/*.swift"
---

# iOS SwiftUI Patterns

## Feature view structure

Every feature view is a top-level `View` that owns the ViewModel and lifecycle, and a
`private struct Content` that renders state. Nothing else in the file touches
`viewModel`.

```swift
import KMPObservableViewModelSwiftUI
import Shared
import SwiftUI

struct FeatureView: View {
    @StateViewModel var viewModel: FeatureViewModel = KoinDependencies().featureViewModel

    var body: some View {
        Content(state: viewModel.state)
            .onAppear(perform: viewModel.onAppear)
            .handleNavigation(viewModel)   // NavigationViewModel only
            .navigationBarHidden(true)     // screens draw their own header
    }
}

private struct Content: View {
    let state: FeatureViewModel.UiState

    var body: some View {
        // UI
    }
}
```

- ViewModels are shared KMP code, injected with `@StateViewModel` from
  `KoinDependencies().featureViewModel` (registered per `new-kmp-feature` §3.2).
- `.onAppear(perform: viewModel.onAppear)` always. `.handleNavigation(viewModel)` only
  when the ViewModel is a `NavigationViewModel`; a `BaseViewModel` screen gets no
  navigation modifier (`new-kmp-feature` Tip 4). Navigation is declarative: the
  ViewModel emits `NavigationState`s, `NavigationHandlerModifier` performs them.
- Callbacks are closure fields on the shared `UiState` (`state.onSendTap`), wired once
  in the ViewModel (`kmp-viewmodel-state`), so `Content` takes only `state`. An older
  screen whose State carries no callbacks takes them as parameters; `Content` never
  reaches into `viewModel` either way.
- Every UI decision derives from state: conditionals read state properties, enabled /
  disabled comes from a derived property, never a stored flag. Conditional pieces are
  `@ViewBuilder` private computed properties; blocks over a screen or any repeated row
  become private views, named per `ui-conventions`.

Two-way inputs bind straight to state and an action:

```swift
TextField(state.emailPlaceholder, text: Binding(get: { state.email }, set: state.onEmailChanged))
```

## Errors

Most errors live in state and render in place — a message field on the screen's State
or a sub-state, shown as styled text where the error happened (`kmp-viewmodel-state`
says where the copy lives). No alert modifier for those.

A screen-blocking error (failed load, failed purchase) is a dialog: the State exposes a
derived `errorAlert: COAlertState?` (title, optional message, actions built from stored
copy and state callbacks), cleared by an `onDismissError()` action, rendered by the
house extension:

```swift
.alert(viewModel.state.errorAlert, onClose: viewModel.state.onDismissErrorTap)
```

`.alert(error: String?, onClose:)` exists for a bare message with a Close button. Guard
`onDismissError()` on the error actually being present: tapping an action button also
fires `onClose`, and the guard keeps that stray dismiss from clobbering a retry in
flight.

## Design system

- Design-system components live in `iosApp/Library/Design/`; location, not a name
  prefix, marks a component as shared. Libraries that already use the `CO` prefix
  (`COPrimaryButton`, `COTextField`) keep it for new components, a grandfathered
  exception to `swift-code-style`; don't introduce the prefix elsewhere.
- Spacing is `.spacingBasicXXXXXS` … `.spacingBasicXXL` from `CGFloat+Spacing.swift`,
  corner radii `.cornerRadiusM` / `.cornerRadiusL` from `CGFloat+CornerRadius.swift`.
  Never a literal.
- Reuse before building: buttons are `COPrimaryButton` (with `isLoading`), inputs
  `COTextField`, button taps get `UIImpactFeedbackGenerator` feedback. Grep
  `Library/Design` and `Common/Views` for an existing component first.
- A tappable row gets `.onTapWithHighlight(action:)` on its content. Don't wrap rows in
  a `Button` with `.buttonStyle(.plain)` and `.contentShape`; the modifier is the house
  pattern and carries the press highlight.
- State-driven animation is `.animation(.easeOut, value: stateProperty)` and
  `.transition(.opacity)`.

## Previews

Every view has a `#Preview`. A `Content` preview builds state through the shared
`+Preview` factories, never a hand-built `UiState(...)`: factories survive renames and
added fields, and a sealed `UiState` has no callable constructor
(`state-model-preview-helpers`).

```swift
#Preview {
    Content(state: .companion.previewSingle())
}
```

Add a named preview per variant worth seeing (`previewError()`, long text, empty list).

## Files and style

A feature is `iosApp/iosApp/Features/{FeatureName}/{FeatureName}View.swift` plus
sibling files for sub-views that outgrow the screen file. Shared pieces live under
`iosApp/iosApp/Library/` (Design, Navigation, Koin) and `iosApp/iosApp/Common/`
(constants, extensions, styles, views); read the project's tree before adding a folder.

Formatting, optionals and naming follow `swift-code-style`; comments follow
`code-comments` (none by default, `// MARK: -` sections per `ui-conventions`); the
"View" suffix, action naming and section order are `ui-conventions`.
