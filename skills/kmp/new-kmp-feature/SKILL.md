---
name: new-kmp-feature
description: Add a new feature or screen to a Kotlin Multiplatform project (shared ViewModel, SwiftUI and Compose screens, DI and navigation registration). Use when creating a new feature or screen. Its shared-only mode, which only the user chooses, builds the shared half from design screenshots and stops at placeholder views.
argument-hint: "[shared-only] <feature name> (+ screenshots of the frames)"
---

# New KMP feature

What to create, where to register it and which builds prove it. What goes inside a file is
the rule named at its step; a rule that is not in context is `.claude/rules/<name>.md`.

## Modes

- Default: the whole feature, both screens included.
- Shared-only: when the user writes `shared-only` or asks for it in words, never by your own
  choice. The last section is its whole delta.

## Steps

1. Take the feature name from the argument, or ask for it; `clean-architecture` says how it
   is formed. `{feature_name}` is the folder (`event_list`), `{FeatureName}` and
   `{featureName}` its Pascal and camel forms with the role (`EventList`, `eventList`).
2. Read one recent feature of this project end to end: its shared `di/`, `domain/`, `data/`
   and `presentation/` files, `+Preview` files included, its SwiftUI view and its Compose screen.
   A new file loads no rule; reading these loads them and shows this project's own names.
   Where that feature and a rule disagree the rule wins: older features predate the rules.
3. Write the shared module in `shared/src/commonMain/kotlin/…/features/{feature_name}/`,
   bottom up (`clean-architecture`, `kmp-architecture`):
   - `data/`: a repository only if the feature needs one of its own; whether it is promoted
     out of the feature instead is `clean-architecture`'s call.
   - `domain/`: the use cases and the failure cases they return.
   - Copy: in a project with `localization.json`, keys under the feature's namespace and its
     `localizationNamespaces` entry (`localization-kmp`); in one without, a
     `{FeatureName}Strings` object like its neighbours'.
   - `presentation/`: `{FeatureName}ViewModel` with its nested `UiState` (`viewmodel-state`,
     `kmp-viewmodel-state`). It declares `onAppear()` only if the screen has work to do when
     it appears, such as its load.
   - `presentation/{FeatureName}UiState+Preview.kt`, and a `+Preview` file per row or tile
     state (`state-model-preview-helpers`).
   - `di/{featureName}Module.kt`, shaped as in `templates.md` beside this file.
   - Unit tests, where the request asks for them (`android-unittest-structure`).
4. Write the SwiftUI screen, `{FeatureName}View.swift` (`kmp-swiftui-bridge`, `swiftui-patterns`).
5. Write the Compose screen after it, mirroring it, in
   `composeApp/src/androidMain/kotlin/…/features/{feature_name}/{FeatureName}Screen.kt`
   (`android-compose-patterns`).
6. Make every registration in the table below, then verify and report.

With one platform only, the other screen is the `templates.md` placeholder, registered all the same.

## Registrations

`<Scene>` is the project's scene type: a sealed interface over the navigation kit's
`AppScene`, in the shared `application/` folder. iOS mirrors it in the three scene files
in `iosApp/iosApp/App/`. File and type names differ per project.

| File | Add |
|---|---|
| shared `features/featureModule.kt` | `{featureName}Module` in the list |
| shared `iosMain`, `KoinDependencies.kt` | `val {featureName}ViewModel: {FeatureName}ViewModel by inject()` |
| shared scene type | `data object {FeatureName} : <Scene>` |
| shared scene-to-analytics mapping, where the project has one | `<Scene>.{FeatureName} -> "{feature_name}"` |
| iOS scene enum | `case {featureName}` |
| iOS `…+Convertible.swift` | `case is <Scene>{FeatureName}: return .{featureName}` |
| iOS `…+Factory.swift` | `case .{featureName}: {FeatureName}View()` |
| Android `library/navigation/mapToDestination.kt` | `is <Scene>.{FeatureName} -> {FeatureName}Scene` and the route object (`android-compose-patterns`) |
| Android `app/App.kt` | `composable<{FeatureName}Scene> { … }`, like its neighbours |

- A screen that a container hosts instead of being navigated to (a tab) takes only the
  first two rows; add it where the container builds its children.
- The compiler catches a missed row, except three that fail only at run time: the module
  list (Koin cannot build the ViewModel), `+Convertible` (its `default` crashes) and
  `App.kt` (navigating there fails). Re-read those three before the builds.

## Verify

Run all three from the project root, in both modes, and fix what they report.

| Proves | Run |
|---|---|
| the shared code compiles and its unit tests pass | `./gradlew :shared:testDebugUnitTest` |
| the Compose screen and the Android registrations | `./gradlew :composeApp:assembleDebug` |
| the Swift files and the Kotlin-to-Swift export | the app scheme built for a simulator: `xcodebuild -project iosApp/iosApp.xcodeproj -scheme iosApp -destination 'generic/platform=iOS Simulator' build` |

- Where Xcode cannot run (not on macOS), `./gradlew :shared:linkDebugFrameworkIosSimulatorArm64`
  stands in for the third. It checks the export and no Swift: say so in the report.
- Never `:shared:build`: it links release frameworks for every target.
- A name that does not resolve: modules are in `settings.gradle.kts`, schemes in
  `xcodebuild -list`, the link task follows the target that declares `binaries.framework`
  in `shared/build.gradle.kts`. With product flavors, one flavor's `assemble…Debug` is enough.
- Done: all three pass, the run-time registrations exist, no `TODO` the request answers is left.
- Report the commands you ran and which passed, the files created by layer, each registration
  by name and every `TODO` left. A failure outside the feature is reported, not worked around.

## Shared-only

Steps 1 to 3 and 6 are unchanged and complete: the shared half is built from the frames
and finished, not thinner. Steps 4 and 5 write the placeholder screens from `templates.md`,
which read no `state` field: a field read now is rewritten when the real UI lands.

- The frames are the spec for `presentation/`. With none attached and no description of
  the screen, ask for them; with a description only, proceed and say in the hand-off that
  the frames were missing.
- Read every frame before asking or writing. Two frames of one screen are usually two
  renderings, not two screens: `viewmodel-state`'s variant-or-status question classifies each.
- Ask at most two things, and only when the frames and the prose leave them open: whether
  the screen navigates away, and where its data comes from (an existing repository or API,
  a new one, nothing yet). Anything else unknown is a `TODO`, not a question.
- What the user described is implemented for real: use cases with bodies, repository
  calls, failures, the load on appear. What nobody described is a `TODO` where it belongs,
  never an invented product decision.
- Whatever can differ per user or per load is a state field, and a repeated row is its own
  row state. Every string a frame shows gets its copy in this phase; copy you cannot read
  waits and is listed.
- Every tappable control is an action named for what it does, never `onTapButton()`. A
  destination that another frame shows is a real `NavigationState`; one not shown, a `TODO`.
- Spacing, colors, typography and asset names stay out of shared code.
- An ambiguous frame takes the reading `viewmodel-state` implies; say so in the hand-off.
- Before the builds, re-check what no placeholder exercises: status types are top level
  (`kmp-viewmodel-state`) and preview factories take no parameters (`state-model-preview-helpers`).
- The report is a hand-off, in the order `templates.md` gives.
