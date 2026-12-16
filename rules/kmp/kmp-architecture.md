---
paths:
  - "**/*.kt"
---

# KMP architecture

Kotlin binding of `clean-architecture`, which owns the layers, feature layout and
naming. How a ViewModel shapes its state is `viewmodel-state` and `kmp-viewmodel-state`.

## Shared module

- Business logic, the domain and data layers and the ViewModels live in the shared
  module's `commonMain`. The UI is Compose on Android and SwiftUI on iOS, which
  reaches shared code through `KoinDependencies`.
- Platform-specific implementations use `expect`/`actual`, in the shared `androidMain` and `iosMain`.
- Architecture kit (`io.github.foshlabs.kmp.architecturekit`): `BaseViewModel`,
  `ViewModelState`, the use case bases.
- Navigation kit (`io.github.foshlabs.kmp.navigationkit`): `NavigationViewModel`, `NavigationState`,
  `AppScene`. Its Compose helpers (`HandleNavigation`, `LocalNavigationManager`,
  `NavigationManager`) are Android-only, in `…navigationkit.compose`.
- Packages start at the project's own root package, read from an existing source
  file, never a hardcoded vendor one. `{package}` stands for it in these rules and skills.

## Features

The feature folder and package are the feature name in snake_case, `features/event_list`:

| File | Holds |
|---|---|
| `di/eventListModule.kt` | the Koin module `eventListModule` |
| `domain/EventListUseCase.kt` | `EventListUseCase` and `EventListUseCaseImpl` |
| `presentation/EventListViewModel.kt` | the ViewModel and its nested `UiState` |
| `data/EventListRepository.kt` | `EventListRepository` and `EventListRepositoryImpl` |

- The name is also the localization namespace, so renaming a feature touches the
  folder, the DI module and the copy's namespace (`localization-kmp`).
- Promoted repositories go in `data/repository/` beside `features/`, promoted
  models and use cases in `domain/`.
- A ViewModel extends `NavigationViewModel<UiState>` when the screen navigates (`navigate()`,
  `NavigationState`), otherwise `BaseViewModel<UiState>`. `UiState` is nested in it and
  implements `ViewModelState`; coroutines run in `viewModelScope.launch`.
- Related use cases are abstract classes grouped in one interface, each over a kit
  base (`UseCase`, `SuspendUseCase`, `FlowUseCase`, `UnitUseCase`,
  `UnitSuspendUseCase`, `UnitFlowUseCase`); the implementations nest in a sealed class:

  ```kotlin
  interface EventListUseCase {
      abstract class Observe : UnitFlowUseCase<List<Event>>()
  }
  sealed class EventListUseCaseImpl : EventListUseCase {
      class Observe(private val repository: EventListRepository) : EventListUseCase.Observe() { … }
  }
  ```

- A repository's implementation takes the `Impl` suffix; DTOs become domain models
  through a `toDomain()` extension; a failure taxonomy is a sealed class.
- Koin: one module per feature, grouped in `registerSharedModules()`. A ViewModel and a use
  case, bound to its abstract class, are `factory`; a repository is `single`, bound to its interface.
  A promoted one registers in `data/dataModule.kt` or `domain/domainModule.kt`, never in a feature's module.
