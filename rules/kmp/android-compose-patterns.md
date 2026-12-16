---
paths:
  - "**/composeApp/**/*.kt"
  - "**/*Screen.kt"
---

# Android Compose patterns

iOS is the source of truth: before writing a Compose screen, read the whole SwiftUI view,
`{FeatureName}View.swift` (folder: `kmp-swiftui-bridge`), and mirror its structure, state reads and callbacks.

```kotlin
@Composable
fun {FeatureName}Screen(navController: NavController) {
    val viewModel: {FeatureName}ViewModel = koinViewModel()
    val state by viewModel.states.collectAsStateWithLifecycle()
    HandleNavigation(viewModel, navController)
    LaunchedEffect(Unit) { viewModel.onAppear() }
    Content(state = state)
}

@Composable
private fun Content(state: {FeatureName}ViewModel.UiState) { … }
```

- `{FeatureName}Screen` holds ViewModel injection and lifecycle only. `Content` holds the project's
  screen scaffold and the UI, and takes only `state`, whose fields are the callbacks
  (`state.onContinueTap()`, `kmp-viewmodel-state`).
- An older screen whose state has no callbacks passes `Content` one lambda per action, named like
  the action (`ui-conventions`); never one string-dispatched `onAction`, never the ViewModel.
- `collectAsStateWithLifecycle()`, never `collectAsState()`.
- `HandleNavigation` only for a `NavigationViewModel`, as `.handleNavigation` on iOS.
- `LaunchedEffect(Unit)` fires again when the screen re-enters after back navigation, as `.onAppear`
  does: add no delay and no one-shot guard.
- A `@Preview(showBackground = true)` builds state through the shared `+Preview` factories
  (`state-model-preview-helpers`), imported by name: `{FeatureName}ViewModel.UiState.previewSingle()`;
  never `UiState(...)`, which breaks on every added field and does not exist for a sealed state.
- Register the route in `app/App.kt`: `composable<{FeatureName}Scene> { {FeatureName}Screen(navController) }`;
  the `{FeatureName}Scene` object is declared in `mapToDestination.kt` (`new-kmp-feature`).
- The back button shows only where iOS shows one.
- Decompose as the iOS view does: a `private @Composable` for a block over 50 to 100 lines, a
  repeated row or a distinct section, named `{Name}Section` or `{Name}Row`. Group with `// MARK: -`
  like the iOS file; any other comment is judged against the Kotlin (`code-comments`), not copied.

| SwiftUI | Compose |
|---|---|
| `Spacer()` | `Spacer(Modifier.weight(1f))` |
| `.padding(.horizontal)` | `.padding(horizontal = Spacing.XXS)` |
| `.safeAreaInset(edge: .bottom)`, a bottom button over a list | a `Box` with the `LazyColumn` (bottom content padding about 80.dp) and the button aligned `Alignment.BottomCenter` |
| a spacing token, `.spacingXXS` or `.spacingBasicXXS` | the same-sized constant, `Spacing.XXS` |
| a text style, `.coTextTitle1()` | `AppTypography.title1` |
| `ThemeColors.shared.textPrimary.color` | `ThemeColors.textPrimary.toComposeColor()` |
| `Image(systemName:)` or a custom image | `rememberAppIconPainter(AppIcon.…)` |

- Spacing, typography, colors and icons are the project's tokens, never literals. Token names
  differ per project, so read `library/design`; where it has no token, use Material 3.
- Design components and common views carry the same names on both platforms: look in
  `library/design/views` and the project's common folder before building one.
- `PaddingValues` cannot mix `horizontal` or `vertical` with one edge: spell out all four.
- Lazy `items(...)` always get a `key`.
