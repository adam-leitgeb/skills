---
paths:
  - "**/androidUnitTest/**/*.kt"
  - "**/commonTest/**/*.kt"
---

# Unit Test Structure

`androidUnitTest` holds the unit tests for the **shared code** (`commonMain`):
business logic, ViewModels, use cases, data layer. Its tree mirrors `commonMain`
exactly, so a test is found by its source path.

| Source (commonMain) | Test (androidUnitTest) |
|---|---|
| `features/login/domain/LoginUseCase.kt` | `features/login/domain/LoginUseCaseTest.kt` |
| `features/login/presentation/LoginViewModel.kt` | `features/login/presentation/LoginViewModelTest.kt` |
| `data/repository/CurrentUserRepository.kt` | `data/repository/CurrentUserRepositoryTest.kt` |
| `domain/validator/UrlValidator.kt` | `domain/validator/UrlValidatorTest.kt` |

- Reusable code (`application/`, `data/`, `domain/`, `library/`) tests under the
  same top-level folder; feature code under `features/<feature_name>/` with the same
  `domain/` / `presentation/` / `data/` subfolders, created only when needed.
- The test package equals the source package, read from the project's own root
  package (never a hardcoded vendor package); the file is `{Source}Test.kt`.

## `commonTest` is the exception

A test whose point is behavior that can differ between the JVM and Kotlin/Native
(surrogate-pair string handling that must be verified on the target that ships it
to iOS) goes in `shared/src/commonTest/`, same mirrored package path. It still runs
under `./gradlew :shared:testDebugUnitTest` and additionally on the native test
tasks (`iosSimulatorArm64Test`), which is the reason to put it there. State that
reason in a doc comment on the test class.
