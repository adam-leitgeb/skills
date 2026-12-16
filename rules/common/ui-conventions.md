---
paths:
  - "**/*.swift"
  - "**/*.kt"
---

# UI Conventions

The naming and organization rules that apply to both platforms — one home,
pointed at from the platform rules.

User-facing copy is never a literal where it is used. In a KMP project it is read through an
`XxxStrings` accessor, authored the way `localization-kmp` gives for the project;
in a Swift app with no shared module it goes through the String Catalog (`ios-architecture`).

## View & Screen Naming

- **iOS (SwiftUI)**: only top-level screen views carry the "View" suffix
  (`LearnView`, `HomeView`). Sub-views and components do not (`TipsSection`,
  `PracticeSection`).
- **Android (Compose)**: only top-level screen composables carry the "Screen"
  suffix (`LearnScreen`, `HomeScreen`). Sub-composables and components do not
  (`TipsSection`, `PracticeSection`).
- A design library whose components already carry the `CO` prefix (`COPrimaryButton`,
  `COEmptyState`) keeps it for new ones; a project without it never introduces one.

## Action Naming

Actions take only what the UI knows (`id: String`, not `row: RowState`) on
both platforms. The names split by platform:

- **Kotlin**: a shared ViewModel's action and the state callback field wired to it
  share one name, `on` + verb + object: `onTapContinue()`, `onChangeEmail`,
  `onSelectCountry`, `onTapDismissError`.
- **Swift methods** follow Apple's API design guidelines (adopted via
  `swift-code-style`): no `on` prefix on methods. A UI-event handler is
  `didTapContinue()`; a method named for its effect is an imperative verb
  phrase (`submitEmail()`, `dismissError()`).
- **Closure properties and parameters** take the same verb-first `on` name on both
  platforms (`state.onTapSend`, `onTapRetry:`); a framework or project API keeps its
  own (`onAppear`, `onDelete`, `onClick`).
- Existing code keeps its names and migrates only with a reason.

Swift code calling a shared Kotlin ViewModel uses the Kotlin names as-is
(`viewModel.onTapContinue()`); the Swift rule governs methods declared in
Swift.

## MARK Sections

`// MARK: -` sections are **topical, not a fixed set** — use the conventional
set for the file's kind and split further when the file earns it:

- **SwiftUI screen views**: `Properties`, `Body`, `Private Views`, `Actions`,
  `Previews`.
- **ViewModels**: `Properties`, `Initialization`, `Actions`, `Helpers` are the
  common ones; add `State builders`, `Loading`, `Observers`, `Analytics` when
  earned.
- **Repositories**: `Properties`, `Methods`.
- **Compose screens ported from iOS**: mirror the iOS file's sections
  (`android-compose-patterns`).
