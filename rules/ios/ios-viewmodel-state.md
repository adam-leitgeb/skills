---
paths:
  - "**/*ViewModel.swift"
  - "**/*View.swift"
---

# iOS ViewModel state

Swift binding of `viewmodel-state` for a new ViewModel written in Swift; an `ObservableObject`
one stays as it is and migrates only with a reason. Where the ViewModel lives and who builds
it is `ios-architecture`; the screen's structure is `swiftui-patterns`.

```swift
@MainActor @Observable final class EventCreateViewModel {
    struct State: Equatable {
        var title = ""
        var status: Status = .idle
        var isSubmitEnabled: Bool { !title.isEmpty && status != .submitting && status != .submitted }
    }
    enum Status: Equatable {
        case idle
        case submitting
        case submitted
        case failed(EventCreateError)
    }
    private(set) var state = State()

    func submit() {
        guard state.isSubmitEnabled else { return }
        state.status = .submitting
        Task { [title = state.title] in
            defer { if state.status == .submitting { state.status = .idle } }
            switch await useCase.createEvent(title: title) {
            case .success:
                state.status = .submitted
            case let .failure(error):
                state.status = .failed(error)
            }
        }
    }
}
```

- One `private(set) var state`, never an observed property per field. `State` is nested: a
  struct, or with variants an enum whose content case carries a struct. Narrow that one before
  each write, and again after an `await`: `guard case var .content(content) = state else { return }`,
  then `state = .content(content)`.
- State and status are `Equatable` and store no closures and no copy. A failure stays the domain
  case; the message or `errorAlert` the view shows is a derived property over `error.message`,
  an extension in `Presentation/EventCreateError+Message.swift`.
- An action is a synchronous method; one with async work writes the in-flight status, then starts
  a `Task`. An error-dismiss action starts with `guard case .failed = state.status else { return }`.
- Keep a task in a property only when a later action cancels it; one that restarts the same work
  always does. It writes the next status, so the cancelled task checks `Task.isCancelled` after
  each `await` and in its `defer` and writes nothing, overriding `viewmodel-state`'s cleanup.
- The screen holds `@State private var viewModel = DependencyContainer.shared.makeEventCreateViewModel()`.
  SwiftUI may evaluate that again on re-creating the view and drop the result, so `init` only stores
  dependencies; an action called from the project's `.onFirstAppear`, else `.onAppear`, starts loading.
- `Content` takes `state` and a closure per action. A two-way control or a sheet gets
  `Binding(get: { state.title }, set: onTitleChange)`: the setter is an action, never a write to state.
