# Templates

Read by `new-kmp-feature` at the step that names it. These are shapes: the rules decide
what goes in them, and the project's sibling files decide every name that differs.
`{package}` is the project's root package (`kmp-architecture`).

## DI module

`di/{featureName}Module.kt`. One `factory` line per use case; no repository line when the
feature has no repository of its own. Where sibling modules build the ViewModel through a
helper (`instanceOf(::{FeatureName}ViewModel)`), do the same.

```kotlin
package {package}.features.{feature_name}.di

val {featureName}Module = module {
    single<{FeatureName}Repository> { {FeatureName}RepositoryImpl(get()) }
    factory<{FeatureName}UseCase.Load> { {FeatureName}UseCaseImpl.Load(get()) }
    factory { {FeatureName}ViewModel(get()) }
}
```

## Placeholder screens

For shared-only mode and for the platform the user left out. Each is its rule's example
with a `Content` that renders the feature name and nothing else. Leave out the `onAppear`
line when the ViewModel declares no `onAppear()`, and the navigation line for a plain
`BaseViewModel`. The name is the one literal these files carry; it goes with the placeholder.

`iosApp/iosApp/Features/{FeatureName}/{FeatureName}View.swift` is `kmp-swiftui-bridge`'s
example with this body in `Content`. `verbatim:` keeps the text out of the String Catalog:

```swift
var body: some View {
    Text(verbatim: "{FeatureName}")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
}
```

`{FeatureName}Screen.kt` is `android-compose-patterns`' example with this `Content`:

```kotlin
@Composable
private fun Content(state: {FeatureName}ViewModel.UiState) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Text(text = "{FeatureName}")
    }
}
```

## Shared-only hand-off

Short, in this order:

1. Read from the frames: every frame accounted for as a rendering, a status or a deliberate
   skip, the actions you inferred, one line each, and every ambiguity you settled by
   choosing. This is the part worth checking.
2. Created: the shared files, by layer.
3. Registered: every registration made, by name, and the copy source touched.
4. Verified: the commands you ran and which passed.
5. Left open: every `TODO` planted and the copy still missing.
6. Next: the two placeholder files to replace, by path, the SwiftUI one first.
