---
paths:
  - "**/androidUnitTest/**/*.kt"
  - "**/commonTest/**/*.kt"
---

# Unit test structure

- Unit tests for the shared code in `commonMain` (business logic, ViewModels, use cases, the
  data layer) go in `androidUnitTest`, whose tree mirrors `commonMain` exactly.
- A test has its source's package (rooted as `kmp-architecture` gives) and path; the file is
  `{Source}Test.kt`.
- Reusable code (`application/`, `data/`, `domain/`, `library/`) tests under the same
  top-level folder; feature code under `features/<feature_name>/` with the same `domain/`,
  `presentation/` and `data/` subfolders, each created only when needed.

| Source (`commonMain`) | Test (`androidUnitTest`) |
|---|---|
| `features/login/presentation/LoginViewModel.kt` | `features/login/presentation/LoginViewModelTest.kt` |
| `domain/validator/UrlValidator.kt` | `domain/validator/UrlValidatorTest.kt` |

## `commonTest` is the exception

A test whose point is behavior that can differ between the JVM and Kotlin/Native, such as
surrogate-pair handling in strings that ship to iOS, goes in `shared/src/commonTest/` at the
same mirrored path: there it also runs on the native test tasks (`iosSimulatorArm64Test`), not
only under `./gradlew :shared:testDebugUnitTest`. Its test class states that reason in a doc
comment.
