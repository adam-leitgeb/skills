---
name: new-kmp-feature
description: Step-by-step checklist for adding a new feature module to a KMP project (shared ViewModel, Android Compose, iOS SwiftUI) — the files to create and the registrations that are easy to forget. Use when creating a new feature or screen. Has a user-chosen shared-only mode that builds the shared half from design screenshots and stops at placeholder views.
argument-hint: "[shared-only] <feature name> (+ screenshots of the frames)"
---

# New KMP Feature

This checklist guides you through creating a new feature/scene in the Kotlin Multiplatform project. Follow these steps in order to ensure all required files and integrations are created.

It covers **what to create and where to register it**. What goes *inside* each piece
lives in its own rule, so each convention has one home:

| Topic | Rule |
|---|---|
| Layers, feature layout, naming | `clean-architecture` |
| Kits, DI, use case and repository shape, packages | `kmp-architecture` |
| State shape, status modelling, error mapping | `viewmodel-state` |
| `UiState` types, callbacks, stored copy, returned failures | `kmp-viewmodel-state` |
| Localized strings | `localization-kmp` |
| `+Preview` state factories | `state-model-preview-helpers` |
| SwiftUI view structure | `swiftui-patterns` |
| Shared ViewModel in a SwiftUI view | `kmp-swiftui-bridge` |
| Compose screen structure | `android-compose-patterns` |
| Unit tests | `android-unittest-structure` |
| Comments and doc comments | `code-comments` |
| View/Screen suffixes, action naming, MARK sections | `ui-conventions` |

## Modes

- **Full** (default): the whole feature in one pass, §1–§5 below.
- **Shared-only**: the user passes `shared-only` in the argument (or says so) and
  usually attaches screenshots of the frames. Build all of the shared code from them
  and stop at placeholder iOS/Android views; the real UI lands later from the same
  frames. §1–§5 still apply; the *Shared-only mode* section after §5 is the delta.
  This mode is the user's call — never pick it yourself.

## 📋 Prerequisites

Before starting, decide on:
- **Feature name**: snake_case, entity-first with the CRUD role as a suffix —
  `event_list`, `event_detail`, `payment_method_create`. Never verb-first. A
  screen with no CRUD role just names the screen (`onboarding`, `settings`).
  The entity stays singular. Full rule: `clean-architecture`; the snake_case folder
  is `kmp-architecture`.
- **Feature display name** (`{FeatureName}`): PascalCase of the **full** feature name,
  role suffix included — `event_list` → `EventList`, `payment_method_create` →
  `PaymentMethodCreate`. Every `{FeatureName}…` derivation below uses it.
- **Feature camelCase name** (`{featureName}`): `eventList`, `paymentMethodCreate` —
  the DI module, the Koin property and the Swift scene case.
- **Package path**: `{package}.features.{feature_name}` — `{package}` is a placeholder
  for **the project's own root package**; read it from any existing source file and use
  it verbatim (never a hardcoded vendor package).

## ✅ Step-by-Step Checklist

### 1. Shared Module (commonMain) - Core Feature Files

#### 1.1 Create Feature Directory Structure
- [ ] Create directory: `shared/src/commonMain/kotlin/.../features/{feature_name}/`
- [ ] Create subdirectories:
  - [ ] `di/` - Dependency injection module
  - [ ] `domain/` - Use cases, domain models
  - [ ] `presentation/` - ViewModels, state models, preview factories
  - [ ] `data/` - Repository and DTOs, when they are this feature's own. A repository or
        domain model the common layer or several features need belongs in the
        shared `data/` / `domain/` beside `features/` instead.

#### 1.2 Create ViewModel
- [ ] Create `presentation/{FeatureName}ViewModel.kt`
  - [ ] Extend `BaseViewModel<UiState>` if the screen does not navigate; extend `NavigationViewModel<UiState>` if it uses `navigate()` / `NavigationState`
  - [ ] Add nested `UiState : ViewModelState`
  - [ ] Implement `onAppear()` and the screen's `onXxx()` actions
  - [ ] Expose each action as a callback field on `UiState` (`val onContinueTap: () -> Unit = {}`),
        wired once in `init` (`kmp-viewmodel-state`); views take `state` only

> **Shape of `UiState` — sealed renderings vs a status field, deriving UI state
> instead of storing flags, stale results, where errors live — is
> `viewmodel-state` with its binding `kmp-viewmodel-state`. Read both before writing
> the State.** In short: sealed
> variants for conditions where the content isn't on screen (loading, error,
> empty), a status field for operations that run while it is (submitting), one
> status instead of several booleans, and everything the UI renders derived
> from it.

- [ ] Add `presentation/{FeatureName}UiState+Preview.kt` factories (`state-model-preview-helpers`)

#### 1.3 Add Localized Strings
- [ ] Add the feature's keys to the project's `localization.json` and use the
      generated `{FeatureName}Strings` facade — see `localization-kmp` for the
      key naming, plurals and codegen wiring.

> Older projects hand-wrote a `{FeatureName}Strings.kt` object with literal
> strings. That is legacy — new features always go through the JSON source and
> codegen.

#### 1.4 Create UseCase Interface and Implementation
- [ ] Create `domain/{FeatureName}UseCase.kt`
  - [ ] Define `interface {FeatureName}UseCase` with abstract classes
  - [ ] Create `sealed class {FeatureName}UseCaseImpl` with implementations
  - [ ] Extend appropriate base classes from architecture kit (`UnitSuspendUseCase`, `SuspendUseCase`, `UnitUseCase`, `UnitFlowUseCase`)

**Template:**
```kotlin
package {package}.features.{feature_name}.domain

import io.github.foshlabs.kmp.architecturekit.UnitSuspendUseCase

interface {FeatureName}UseCase {
    // TODO: Add use case definitions here
    // Example:
    // abstract class LoadData: UnitSuspendUseCase<Data>()
}

sealed class {FeatureName}UseCaseImpl: {FeatureName}UseCase {
    // TODO: Add use case implementations here
}
```

#### 1.5 Create Repository (if the feature needs one)

Decide where it lives before writing it:

- **This feature's own** → `features/{feature_name}/data/{FeatureName}Repository.kt`,
  registered `single` in the feature's own module (§1.6).
- **Needed by the common layer, or by several features** → the shared `data/repository/`
  beside `features/`. Name it for the bare entity with **no role suffix**, and register
  it in the shared data module that `registerSharedModules()` already aggregates —
  **not** in a feature module. A feature module owning it makes the common layer depend
  on a feature. Read the project's existing shared tree to confirm the sub-path and the
  module that owns it; don't assume.

- [ ] Define `interface {FeatureName}Repository`
- [ ] Create `class {FeatureName}RepositoryImpl : {FeatureName}Repository`
- [ ] Add MARK comments: Properties, Methods

**Template** — the feature-own case. For the shared case, swap the package for the
project's shared repository package and drop the role suffix from the name.
```kotlin
package {package}.features.{feature_name}.data

interface {FeatureName}Repository {
    // TODO: Add repository methods here
}

class {FeatureName}RepositoryImpl: {FeatureName}Repository {
    
    // MARK: - Properties
    
    // TODO: Add properties if needed
    
    // MARK: - Methods
    
    // TODO: Implement repository methods here
}
```

#### 1.6 Create DI Module
- [ ] Create `di/{featureName}Module.kt`
  - [ ] Register repository as `single<{FeatureName}Repository> { {FeatureName}RepositoryImpl() }` —
        **only if it is this feature's own**; a promoted one is registered in the shared
        data module instead (§1.5)
  - [ ] Register use cases as `factory<{FeatureName}UseCase.{UseCaseName}> { {FeatureName}UseCaseImpl.{UseCaseName}(...) }`
  - [ ] Register ViewModel as `factory { {FeatureName}ViewModel(...) }`

**Template:**
```kotlin
package {package}.features.{feature_name}.di

import {package}.features.{feature_name}.data.{FeatureName}Repository
import {package}.features.{feature_name}.data.{FeatureName}RepositoryImpl
import {package}.features.{feature_name}.domain.{FeatureName}UseCase
import {package}.features.{feature_name}.domain.{FeatureName}UseCaseImpl
import {package}.features.{feature_name}.presentation.{FeatureName}ViewModel
import org.koin.dsl.module

val {featureName}Module = module {
    // Register repository
    single<{FeatureName}Repository> { {FeatureName}RepositoryImpl() }
    
    // Register use cases
    // factory<{FeatureName}UseCase.LoadData> { {FeatureName}UseCaseImpl.LoadData(get()) }
    
    // Register ViewModel
    factory { 
        {FeatureName}ViewModel(
            // TODO: Add use case parameters here
        )
    }
}
```

#### 1.7 Register Feature Module
- [ ] Open `shared/src/commonMain/kotlin/.../features/featureModule.kt`
- [ ] Add import: `import {package}.features.{feature_name}.di.{featureName}Module`
- [ ] Add module to list: `{featureName}Module,`

### 2. TemplateAppScene Integration

> The scene **type** is `TemplateAppScene` (Kotlin sealed interface, Swift enum),
> but it lives in a file called `AppScene.kt` / `AppScene.swift`. Check the actual
> names in the project before creating anything.

#### 2.1 Add TemplateAppScene to Shared Module
- [ ] Open `shared/src/commonMain/kotlin/.../application/AppScene.kt`
- [ ] Add: `data object {FeatureName}: TemplateAppScene`

#### 2.2 Add TemplateAppScene to Android Navigation
- [ ] Open `composeApp/src/androidMain/kotlin/.../library/navigation/mapToDestination.kt`
- [ ] Add case to `when` expression: `is TemplateAppScene.{FeatureName} -> {FeatureName}Scene`
- [ ] Add serializable object: `@Serializable object {FeatureName}Scene`

> The Compose route type is **`{FeatureName}Scene`**, a separate `@Serializable object`
> declared in this file — not the `TemplateAppScene.{FeatureName}` member it maps from.
> `App.kt` then registers `composable<{FeatureName}Scene>`. This note is the one home
> for that rule; other skills point here.

#### 2.3 Add TemplateAppScene to iOS Navigation
- [ ] Open `iosApp/iosApp/App/AppScene.swift`
  - [ ] Add case: `case {featureName}`
- [ ] Open `iosApp/iosApp/App/AppScene+Convertible.swift`
  - [ ] Add case: `case is TemplateAppScene{FeatureName}: return .{featureName}`
- [ ] Open `iosApp/iosApp/App/AppScene+Factory.swift`
  - [ ] Add case: `case .{featureName}: {FeatureName}View()`

#### 2.4 Add Analytics Key (optional – if your project has analytics)
- [ ] If using analytics, add case to your scene analytics mapping: `is TemplateAppScene.{FeatureName} -> "{feature_name}"`
  - [ ] Use snake_case for the analytics screen ID (e.g., `profile`, `payment_method`)

### 3. iOS Implementation

#### 3.1 Create iOS View
- [ ] Create directory: `iosApp/iosApp/Features/{FeatureName}/`
- [ ] Create `{FeatureName}View.swift`
  - [ ] Use `@StateViewModel` property wrapper
  - [ ] Inject ViewModel: `KoinDependencies().{featureName}ViewModel`
  - [ ] Create private `Content` struct; replace the template's placeholder body with the
        real UI (`swiftui-patterns`, `kmp-swiftui-bridge`) — shared-only mode keeps the placeholder
  - [ ] Add lifecycle modifiers: `.onAppear` always; `.handleNavigation` only for a `NavigationViewModel` (see Tip 4)
  - [ ] Add preview support — the `#Preview` builds state through the `+Preview` factory from §1.2 (`.companion.previewSingle()`), never a bare `UiState(...)` initializer: a sealed `UiState` has no callable constructor, and a growing one breaks the preview on every added field

**Template:**
```swift
import KMPObservableViewModelSwiftUI
import Shared
import SwiftUI

struct {FeatureName}View: View {
    @StateViewModel var viewModel: {FeatureName}ViewModel = KoinDependencies().{featureName}ViewModel

    var body: some View {
        Content(
            state: viewModel.state
        )
        .onAppear(perform: viewModel.onAppear)
        .handleNavigation(viewModel)   // NavigationViewModel only — drop for a plain BaseViewModel
        .navigationBarHidden(true)
    }
}

private struct Content: View {
    let state: {FeatureName}ViewModel.UiState

    var body: some View {
        VStack {
            Text("{FeatureName}")
                .font(.title)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Previews

#Preview {
    Content(
        state: .companion.previewSingle()
    )
}
```

#### 3.2 Register ViewModel in KoinDependencies
- [ ] Open `shared/src/iosMain/kotlin/.../KoinDependencies.kt`
- [ ] Add import: `import {package}.features.{feature_name}.presentation.{FeatureName}ViewModel`
- [ ] Add property: `val {featureName}ViewModel: {FeatureName}ViewModel by inject()`

### 4. Android Implementation (Optional - if needed)

#### 4.1 Create Android Composable
- [ ] Create directory: `composeApp/src/androidMain/kotlin/.../features/{feature_name}/`
- [ ] Create `{FeatureName}Screen.kt` composable
- [ ] Inject ViewModel using Koin
- [ ] Implement UI using Jetpack Compose
- [ ] Register the route in `app/App.kt`: `composable<{FeatureName}Scene> { {FeatureName}Screen(navController = navController) }` — the route object comes from §2.2

### 5. Verification Checklist

- [ ] All files compile without errors
- [ ] ViewModel extends `BaseViewModel<UiState>` or `NavigationViewModel<UiState>` (if screen uses navigation)
- [ ] `UiState` implements `ViewModelState`
- [ ] Repository created, if the feature needs one
- [ ] Repository registered as `single` — in the feature module if feature-own, in the shared data module if promoted
- [ ] DI module registered in `featureModule.kt`
- [ ] TemplateAppScene added to all three locations (shared, Android, iOS)
- [ ] Analytics key added (if project uses analytics)
- [ ] iOS ViewModel registered in `KoinDependencies`
- [ ] iOS View follows the standard pattern
- [ ] Android route registered in `App.kt` (if the Android screen was created)
- [ ] Strings come from `localization.json`, not literals
- [ ] All TODO comments addressed or documented

## 🧩 Shared-only mode

Phase one of a two-phase feature. Everything in §1 and §2 is built **in full**; §3
and §4 produce placeholders that compile, navigate and render nothing but the
feature name. Compiling is the deliverable.

### Inputs

Take the feature name from the argument; ask for it if missing. Expect screenshots
(frames exported from Figma) alongside it — they are the spec for the presentation
layer. If none were attached and the prose doesn't describe the screen, ask for them;
otherwise proceed from the prose, note the missing frames in the hand-off, and expect
more `TODO`s.

**Read the frames before asking anything.** They usually settle the first question
on their own — a control that leaves the screen means `NavigationViewModel`. Then ask
only what is still open, and at most these two:

1. **Does the screen navigate away?** → `NavigationViewModel<UiState>` vs
   `BaseViewModel<UiState>`. Ask only if no frame shows a way off the screen and the
   prose doesn't say.
2. **Where does its data come from?** — an existing repository/API, a new one, or
   nothing yet. Frames rarely answer this one.

Anything else you can't infer becomes a `TODO` in the scaffold, not a question.

### How complete is "complete"

- Behavior the user described → implement it for real: a `UiState` shaped per
  `viewmodel-state`, use cases with real bodies, repository calls, the error
  taxonomy, `onAppear()` doing the actual load. Frames settle the state shape and the
  actions; data calls only where the prose or question 2 answers them.
- Behavior nobody described → the `TODO`-stub templates above. Don't invent product
  decisions to fill them.

The point of the split is that the shared half is *finished*, not thinner. Phase two
should be writing views against a State that already holds everything they need.

**Strings.** Every string the `UiState` carries needs a key in `localization.json`
and the feature's namespace registered in `localizationNamespaces` in
`shared/build.gradle.kts` (`localization-kmp`); without the entry the codegen emits no `{FeatureName}Strings`
and the build fails. With screenshots that is most of the screen's copy, and
`kmp-viewmodel-state` wants visible copy stored on the State with a localized
default, so it lands in this phase. Only copy you can't read anywhere waits.

### Reading the screenshots

Read all frames before writing the `UiState`; a second frame of the same screen is
usually a second rendering, not a second screen.

- **Frames → state shape.** Classify each frame with `viewmodel-state`'s test —
  *while this is true, can the user still see and use the content?* A spinner or
  error frame fails it (sealed variant); a dimmed button or inline spinner passes it
  (status on the content state). Enabled/disabled pairs are a derived property, not a
  stored flag.
- **Content → fields.** Anything that could differ per user or per load — labels,
  values, counts, badges — is a `UiState` field. Repeated rows become their own row
  state with `previewSingle()` / `previewList()` (`state-model-preview-helpers`).
  Static copy is still a field.
- **Controls → actions.** Every tappable element is an `on{Action}()` on the
  ViewModel, exposed as a closure field on `UiState` (`onConfirmPaymentTap`) wired once
  in `init` (`kmp-viewmodel-state`), so views take `state` only. Name it for what it
  does, never a generic `onTapButton()`. A destination visible in another frame gets a real
  `NavigationState` case; one you can't see, a `TODO`.
- **Ignore the pixels.** Spacing, colors, typography and asset names are phase two's
  problem; nothing about them belongs in shared code.

When a frame is genuinely ambiguous, pick the reading `viewmodel-state` implies,
note it in the hand-off, and move on.

### Leave the views empty

- **iOS**: §3.1's template verbatim — its placeholder `Content` is already the
  placeholder this mode wants. Drop `.handleNavigation` for a plain `BaseViewModel`.
  Register the ViewModel in `KoinDependencies.kt` (§3.2) or iOS won't build.
- **Android**: the `Screen` half of `android-compose-patterns`' template, calling a
  placeholder `Content(state)` that renders only the feature name in a centered `Box`.
  Drop `HandleNavigation` for a plain `BaseViewModel`. Register the route in `App.kt`
  (§4.1).
- Neither placeholder reads `state` fields. Reading them now means rewriting them in
  phase two.

### Verify it builds

Android first; `assembleDebug` compiles the shared module's common and Android halves
transitively:

```bash
./gradlew :composeApp:assembleDebug
```

Then iOS. **If the project has an Xcode scheme, build the app in Xcode** — the only
step that compiles the Swift you wrote (three `AppScene*.swift` cases, the
placeholder view) and it links the framework itself. Only when Xcode is unavailable
(no scheme, not on macOS) run the link task alone; it exercises the Kotlin→Swift
export but checks no Swift:

```bash
./gradlew :shared:linkDebugFrameworkIosSimulatorArm64
```

Don't use `:shared:build` — it links release frameworks for every target and runs the
whole test suite for nothing. If a task name doesn't resolve, read
`settings.gradle.kts` for the module names and `shared/build.gradle.kts` for the
target declaring `binaries.framework`; a CocoaPods or XCFramework setup names the link
task differently.

Re-check two export rules here: status types sit at **top level** (nested ones
flatten into concatenated Swift names — `kmp-viewmodel-state`), and preview
helpers take **no parameters** (`state-model-preview-helpers`, hard rule 1).

Report what you actually ran and what passed, and which iOS path you took. A failure
outside the feature (missing SDK, unrelated breakage) is reported, not papered over.

### Hand off

Short, in this order:

- **Read from the frames** — the renderings, status and actions you inferred, one line
  each, plus any ambiguity you resolved by choosing. This is the part worth checking.
- **Created** — the shared files, by layer.
- **Registered** — every registration site (§1.7, §2, §3.2, the `App.kt` route, the
  `localizationNamespaces` entry), confirmed by name.
- **Left open** — every `TODO` planted and copy still missing from `localization.json`.
- **Next** — the two placeholder views to replace, by path. Phase two is
  `swiftui-patterns` and `kmp-swiftui-bridge` for the iOS screen, then `android-compose-patterns`
  to mirror it.

### Shared-only checklist

- [ ] Every supplied frame accounted for — as a rendering, a status, or a deliberate skip
- [ ] Each visible control has an `on{Action}()` and a matching callback field on `UiState`; each varying element has a field
- [ ] Visible copy stored on `UiState` with keys in `localization.json`, namespace registered
- [ ] `UiState` (or its sealed base) declares `companion object`; previews call `.companion.previewX()`
- [ ] No spacing/color/typography leaked into shared code
- [ ] §5 verification checklist passes; nothing stubbed that the request specified
- [ ] Both placeholders present, lifecycle wired, `Content` still a placeholder reading no fields
- [ ] `:composeApp:assembleDebug` passed, plus the iOS side, and which path you took is reported

## 📝 Naming Conventions Reference

| Type | Convention | Example |
|------|-----------|---------|
| Feature directory | snake_case, entity-first, singular, role suffix | `event_list`, `payment_method_create` |
| Feature class prefix `{FeatureName}` | PascalCase of the **full** folder name, role suffix included | `EventList`, `PaymentMethodCreate` |
| ViewModel | `{FeatureName}ViewModel` | `EventListViewModel` |
| UseCase | `{FeatureName}UseCase` | `EventListUseCase` |
| Repository (feature-own) | `{FeatureName}Repository` | `EventListRepository` |
| Repository (promoted to shared `data/`) | `{Entity}Repository` — no role suffix | `EmergencyContactRepository` |
| DI Module | `{featureName}Module` | `eventListModule` |
| Screen state | `UiState` (nested) | `EventListViewModel.UiState` |
| Action methods | `on{ActionName}()` | `onTapContinue()`, `onSelectItem()` |
| iOS View | `{FeatureName}View` | `EventListView` |
| Package | `{package}.features.{feature_name}` | `{package}.features.event_list` |

## 💡 Tips

1. **Start with the skeleton**: Create all files with TODO comments first, then implement
2. **Follow existing patterns**: Look at a recent feature in *this* project for reference — older ones may predate current conventions
3. **Test incrementally**: After each major step, verify compilation
4. **Navigation**: For screens that navigate, use `NavigationViewModel` and `navigate(NavigationState)`; in the UI that is `HandleNavigation(viewModel, navController)` on Compose and `.handleNavigation(viewModel)` on SwiftUI. For screens that do not navigate, use `BaseViewModel` and add neither.
5. **Errors**: a use case's failure modes are a sealed taxonomy in the feature's `domain/`, carrying data only; the error→copy mapping is a named extension in `presentation/` — see `clean-architecture` and `viewmodel-state`

## 🚨 Common Mistakes to Avoid

- ❌ Forgetting to register module in `featureModule.kt`
- ❌ Missing TemplateAppScene in one of the three locations (shared, Android, iOS)
- ❌ Forgetting to add analytics key (if project uses analytics)
- ❌ Not registering ViewModel in `KoinDependencies` for iOS
- ❌ Mapping the scene in `mapToDestination.kt` but never adding `composable<{FeatureName}Scene>` to `App.kt` — navigating to it then fails at runtime
- ❌ Forgetting to register the Repository as `single` wherever it ended up living
- ❌ ViewModels calling repositories directly (must use UseCases)
- ❌ Missing lifecycle modifiers in iOS View (`.onAppear`; `.handleNavigation` when the ViewModel is a `NavigationViewModel`)
- ❌ Naming a feature verb-first (`create_event`) or plural (`events`) instead of `event_create` / `event_list`
- ❌ Putting a repository every feature needs inside one feature instead of the shared `data/`
- ❌ Hand-writing a `{FeatureName}Strings.kt` with literal strings instead of adding keys to `localization.json`
