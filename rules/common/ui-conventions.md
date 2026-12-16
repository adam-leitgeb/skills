---
paths:
  - "**/*.swift"
  - "**/*.kt"
---

# UI conventions

User-facing copy is never a literal where it is used. In a KMP project it is read through an
`XxxStrings` accessor, authored the way `localization-kmp` gives for the project; in a Swift
app with no shared module it goes through the String Catalog (`ios-architecture`).

## View naming

- Only a top-level screen carries a suffix: `View` in SwiftUI (`LearnView`, `HomeView`),
  `Screen` in Compose (`LearnScreen`, `HomeScreen`). Sub-views, sub-composables and components
  carry neither (`TipsSection`, `PracticeSection`).
- A design library whose components already carry the `CO` prefix (`COPrimaryButton`,
  `COEmptyState`) keeps it for new ones; a project without it never introduces one.

## Action naming

- An action takes only what the UI knows (`id: String`, not `row: RowState`), on both platforms.
- Kotlin: a shared ViewModel's action and the state callback field wired to it share one name,
  `on` + verb + object: `onTapContinue()`, `onChangeEmail`, `onSelectCountry`, `onTapDismissError`.
- Closure properties and parameters take the same verb-first `on` name on both platforms
  (`state.onTapSend`, `onTapRetry:`); a framework or project API keeps its own (`onAppear`,
  `onDelete`, `onClick`).
- A method declared in Swift takes no `on` prefix (Apple's API design guidelines, via
  `swift-code-style`): a UI-event handler is `didTapContinue()`; a method named for its effect
  is an imperative verb phrase (`submitEmail()`, `dismissError()`).
- Swift calling a shared Kotlin ViewModel uses the Kotlin names as-is (`viewModel.onTapContinue()`).
- Existing code keeps its names and migrates only with a reason.

## MARK sections

`// MARK: -` sections are topical, not a fixed set: use the set for the file's kind and split
further when the file earns it.

- SwiftUI screen view: `Properties`, `Body`, `Private Views`, `Actions`, `Previews`.
- ViewModel: commonly `Properties`, `Initialization`, `Actions`, `Helpers`; add `State builders`,
  `Loading`, `Observers`, `Analytics` when earned.
- Repository: `Properties`, `Methods`.
- Compose screen ported from iOS: the iOS file's sections (`android-compose-patterns`).
