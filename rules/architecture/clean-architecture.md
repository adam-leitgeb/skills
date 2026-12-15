---
paths:
  - "**/*.kt"
---

# Clean architecture

The same layers, feature layout and names on every platform. Base types, DI,
folder case and how an interface is declared come from the platform's binding
(Kotlin: `kmp-architecture`). Governs new code; existing code that predates it
migrates only with a reason.

## Layers

| Layer | Holds |
|---|---|
| presentation | ViewModels and UI |
| domain | use cases, models, business logic |
| data | repositories, DTOs, data sources |

- A ViewModel never calls a repository; it goes through a use case.
- Every use case and repository is declared as an interface.
- A repository returns domain models, never its DTOs.
- Failure modes are a closed set of typed cases in the domain layer
  (a sealed class, a Swift enum), carrying data only. User-facing copy is
  presentation's job: a domain type never imports presentation.

## Features

- A feature is one folder under `features/` with a subfolder per layer:
  `presentation`, `domain`, and `data` only if it needs one.
- `data/` and `domain/` also exist beside `features/`, laid out like the feature
  layers, for code that is no longer one feature's own. Read the existing tree
  before placing a file.
- Promote a repository, model or use case there when non-feature code depends on
  it (a sign-out use case) or several features use it; left in a feature, the
  common layer would depend on a feature. Judge case by case: a repository only
  one feature reads may stay there even when another screen calls it.

## Naming

- A feature is named entity-first with its CRUD role as a suffix: `EventList`,
  `EventDetail`, `EmergencyContactCreate`. Never verb-first: `CreateEvent` sorts
  one entity's screens to opposite ends of the tree.
- The role is one of `list`, `detail`, `create`, `edit`, `delete`. No synonyms
  (`edit`, never `update`): correcting one later renames everything derived from
  the feature name, not one folder.
- A screen with no CRUD role names the screen: `Onboarding`, `Settings`.
- The entity is singular in folder and type names even when it holds many:
  `EventList`, `EventPage`, `EmergencyContactRepository`. Plural survives only in
  verb phrases that act on many and in database table names.
- A feature's ViewModel, use case and repository carry the full feature name, role
  included: `EventListViewModel`, `EventListUseCase`, `EventListRepository`.
- Promoted out of a feature, a use case or repository drops the role and keeps the
  bare entity: `EmergencyContactRepository`. The name then says which layer it is in.
