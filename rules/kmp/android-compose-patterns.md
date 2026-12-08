---
paths:
  - "**/composeApp/**/*.kt"
  - "**/*Screen.kt"
---

# Android Compose Patterns

In a KMP project the shared ViewModel and the SwiftUI screen usually exist first.
**iOS is the source of truth**: read the whole iOS view
(`iosApp/iosApp/Features/{FeatureName}/{FeatureName}View.swift`) before writing
the Compose screen, then mirror its structure, state reads and callbacks. The
shared `UiState` compile-checks most mismatches.

> Design-system assumption: `Spacing` constants, `AppTypography`, `ThemeColors`,
> `AppIcon` and `CO*` components (`COScaffold`, `COPrimaryButton`, …). Without
> one, map to Material 3 with shared design tokens; the structure below still holds.

## Screen structure

Split exactly like iOS's `FeatureView` (lifecycle) / `Content` (UI):

```kotlin
@Composable
fun {FeatureName}Screen(navController: NavController) {
    val viewModel: {FeatureName}ViewModel = koinViewModel()
    val state by viewModel.states.collectAsStateWithLifecycle()

    HandleNavigation(viewModel, navController)   // NavigationViewModel only
    LaunchedEffect(Unit) { viewModel.onAppear() } // mirrors iOS .onAppear

    Content(state = state)
}

@Composable
private fun Content(state: {FeatureName}ViewModel.UiState) {
    COScaffold(title = {FeatureName}Strings.title(), showBackButton = true) { padding ->
        // UI matching the iOS Content struct, using `padding`
    }
}
```

- Top-level `Screen`: ViewModel injection and lifecycle **only**, no `COScaffold`.
- `Content`: holds `COScaffold` and the UI; receives `state` only. Callbacks are
  closure fields on the shared `UiState` (`state.onTapContinue()`), wired in the
  ViewModel (`kmp-viewmodel-state`). An older screen whose State carries no callbacks
  takes one lambda per action as a parameter, named like the action
  (`ui-conventions`); never a single string-dispatched `onAction`, and never
  `viewModel` reached into from `Content`.
- `collectAsStateWithLifecycle()`, never `collectAsState()`.
- `HandleNavigation` is present iff the ViewModel is a `NavigationViewModel`
  (`new-kmp-feature` Tip 4), mirroring iOS `.handleNavigation`.
- `LaunchedEffect(Unit)` re-fires when the screen re-enters after back navigation,
  exactly like `.onAppear`. That is parity, so don't add delays or one-shot guards.

## Translating SwiftUI

| iOS (SwiftUI) | Android (Compose) |
|---|---|
| `VStack` / `HStack` | `Column` / `Row` |
| `LazyVStack` / `LazyHStack` | `LazyColumn` / `LazyRow` |
| `ScrollView` | `Column` + `verticalScroll(rememberScrollState())`, or `LazyColumn` |
| `ForEach` | `items(list, key = { it.id })` |
| `Spacer()` | `Spacer(Modifier.weight(1f))` |
| `.padding(.horizontal)` | `.padding(horizontal = Spacing.XXS)` |
| `.safeAreaInset(edge: .bottom)` | `Box` child aligned `Alignment.BottomCenter` |
| `.spacingBasicXXS` … | `Spacing.XXS` … (XXXXXS=2dp, XXXS=8, XXS=16, XS=20, S=24, M=32, L=40, XL=48, XXL=64) |
| `.coTextTitle1()` … | `AppTypography.title1` … |
| `ThemeColors.shared.textPrimary.color` | `ThemeColors.textPrimary.toComposeColor()` |
| `Image(systemName:)` / custom image | `rememberAppIconPainter(AppIcon.…)` |
| `action:` / closures | `onClick:` / lambdas |
| `FeatureStrings.Button().confirm()` | `FeatureStrings.Button.confirm()` (no `.shared`/`()`) |
| `.uppercased()` | `.uppercase()` |

Spacing, typography, colors and icons come from these tokens, never literals.
Design-system components and common views exist on both platforms under matching
names; grep `library/design/views` and `common/views` before building new UI.
`PaddingValues` cannot mix `horizontal`/`vertical` with a single edge: spell out all
four when the bottom differs. Lazy `items(...)` always get a `key`.

A bottom button over a list is a `Box` with the `LazyColumn` (bottom content padding
≈ 80.dp) and the button aligned `Alignment.BottomCenter`.

## Decomposition and navigation

- Match the iOS view breakdown: a `private @Composable` for any block over ~50–100
  lines, any repeated row, any distinct section. `{Name}Section`, `{Name}Row`,
  descriptive helpers. Group with `// MARK: -` like the iOS file; no other comments
  (`code-comments` applies, judged against the Kotlin, not copied from Swift).
- Register the route in `composeApp/src/androidMain/.../app/App.kt`:
  `composable<{FeatureName}Scene> { {FeatureName}Screen(navController = navController) }`.
  The `{FeatureName}Scene` object comes from `mapToDestination.kt`
  (`new-kmp-feature` §2.2). Show the back button iff iOS does.
