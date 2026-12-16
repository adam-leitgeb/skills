---
paths:
  - "**/*.swift"
  - "**/Localizable.xcstrings"
---

# iOS architecture

Swift binding of `clean-architecture`, which owns the layers, feature layout and naming, for an
app with no shared Kotlin module. Both bind new code only. State shape is `ios-viewmodel-state`.

## Layout

The app target holds `App/` (the `@main` struct, `DependencyContainer.swift`), `Features/`, and
the promoted `Domain/` and `Data/`. Code a widget or watch target also compiles goes in a root
`Shared/` folder, laid out the same way. A feature folder is the feature name, `Features/EventList`:

| File | Holds |
|---|---|
| `Domain/EventListUseCase.swift` | `EventListUseCaseProtocol` and `EventListUseCase` |
| `Domain/EventListError.swift` | the feature's failure cases |
| `Data/EventListRepository.swift` | `EventListRepository` and `EventListRepositoryImpl` |
| `Presentation/EventListViewModel.swift` | the ViewModel |
| `Presentation/EventListView.swift` | the screen (`swiftui-patterns`) |
| `Presentation/EventListStrings.swift` | the feature's copy |

## Contracts

- A use case is one protocol per feature with a method per operation. The protocol takes the
  `Protocol` suffix and the `final class` the bare name; a repository is the reverse, a
  bare-named protocol and a class with the `Impl` suffix.
- A use case that can fail returns `Result` over the feature's failure enum instead of
  throwing, as in `func loadEvents() async -> Result<[Event], EventListError>`: an untyped
  `throws` loses the closed set. A repository may throw; the use case maps what it catches.
- The failure enum conforms to `Error`, never `LocalizedError`, whose `errorDescription` would
  put copy in the domain. It and an error type a repository throws are top level, over
  `swift-code-style`'s nesting line: a protocol cannot nest a type.

## Dependency injection and navigation

- No DI framework. `DependencyContainer` has a `static let shared`; every repository, use case
  and ViewModel is a `private(set) lazy var` on it, a repository or use case typed as its
  protocol. A ViewModel that takes an argument or must start fresh each time its screen opens
  (a create form) is built by a method on it instead, `makeEventDetailViewModel(id:)`.
- A repository, use case or ViewModel takes its dependencies through `init` and never reads
  `DependencyContainer.shared`; a screen reads it for its own ViewModel.
- Navigation is SwiftUI's own, with no router or coordinator. A sheet or cover is presented
  from the ViewModel's state; a push that needs no logic stays in the view that owns the
  `NavigationStack`, as a `@State` path over a nested `enum Destination: Hashable`.
- A deep link is handled in the `App` struct, which calls an action on the container's
  ViewModel for the screen that presents the destination.

## Localization

- Copy lives in the String Catalog `Localizable.xcstrings` under hand-written keys: kebab-case
  segments joined by dots, the feature first (`event-list.empty-state.title`), each with
  `"extractionState": "manual"` and a translation in every language the catalog has.
- `EventListStrings` is a struct with a `let` per string, resolved where it is declared:
  `let title = "event-list.title".localized`, the project's `String` extension over
  `NSLocalizedString`. Groups are nested structs. Views and ViewModels read copy only through it.
