---
paths:
  - "**/localization.json"
  - "**/*Strings*.kt"
  - "**/*Strings*.swift"
  - "**/library/localization/**"
---

# Localization (KMP)

Strings are authored **once** in `shared/src/commonMain/resources/localization.json`
and consumed by both Compose and SwiftUI. The `generateLocalization` Gradle task
turns the JSON into type-safe `XxxStrings` objects (generated, `// GENERATED — do not
edit`, not committed); at runtime `Localizer` resolves keys to plain `String`s. No
third-party library, no `.xcstrings`, no `strings.xml`. The JSON reaches Android as
an asset and iOS through the "Copy KMP Resources" build phase. Where the project keeps
a contributor-facing `docs/localization.md`, this is its condensed mirror.

## JSON format

A flat object keyed by the full dotted key; each value maps language codes to text.
`en` is required for every key; other languages fall back to it. A value is either a
plain string (singular) or an object of CLDR category → string (plural: `zero`,
`one`, `two`, `few`, `many`, `other`). A key has the same shape in every language,
and a plural key's base language always has `other`.

```json
{
  "profile.title":       { "en": "Your profile", "de": "Dein Profil" },
  "profile.count": {
    "en": { "one": "%1$d item",    "other": "%1$d items" },
    "pl": { "one": "%1$d pozycja", "few": "%1$d pozycje", "many": "%1$d pozycji" }
  }
}
```

## Keys (the codegen contract)

- A key is `<namespace>.<element_path>`: lowercase ASCII, `.`-separated, snake_case
  segments. The namespace selects the target package and object through the
  **namespace registry** `localizationNamespaces` in `shared/build.gradle.kts`;
  every new namespace needs an entry there or the shared module fails on unresolved
  `XxxStrings` references. A feature's namespace is its folder name
  (`kotlin-multiplatform-architecture` naming), so renaming a feature changes the
  key prefixes, the registry entry and every call site together.
- Remaining segments become a lowerCamelCase function:
  `profile.list.add_button` → `listAddButton()`.
- Placeholders are positional: `%1$s` → `String` param, `%1$d` → `Int` param,
  `%%` a literal percent. Substitution is plain text, not locale-aware formatting.
- A plural key's **first placeholder must be `%1$d`**; it is both the count selector
  and argument 1, and codegen emits `fun count(arg0: Int)` calling `localisePlural`.
  Placeholders must match across all categories of a language.
- The build fails on a leading-digit segment, a name collision inside an object, or a
  Kotlin keyword as a function name.
- Dispatch logic (a `title()` choosing between two accessors) is not a string; it
  belongs on the type doing the choosing, never in the generated object.

## Adding a string, adding a language

A string: add the key with at least `en` to the JSON, call the generated accessor
(`ProfileStrings.title()` in Kotlin, `ProfileStrings().title()` in Swift), run a
Gradle sync so codegen regenerates.

A language with plural keys is **three steps**, guarded by tests: translate every
category that language's rules can produce; add a `pluralCategory` branch in
`library/localization/PluralRules.kt` (and the primary subtag to `pluralLanguages`);
add a `PluralRulesTest` row against the CLDR sample data. An expansion-guard test
fails the build if a language in the JSON has no branch, since the selector would
silently return `other` for every count.

## In state and views

- `UiState` fields stay plain `String`; never expose an `XxxStrings` type to the UI.
- Anything a preview renders is a **stored field with a localized default**
  (`val title: String = ProfileStrings.title()`), so a `+Preview` factory can
  override it. The map is never loaded in a preview process, so copy resolved in a
  computed getter or inside a derived sub-state renders as the raw key.
- A computed getter (`get() = ProfileStrings.title()`) is only for fields no preview
  reads: it re-resolves on language change but cannot be overridden.
- Stored defaults resolve when `UiState()` is constructed; state built during startup
  may resolve before the map loads. If a raw key shows at runtime, check that order.
- Never hardcode user-facing English in `*.kt` / `*.swift`.

`kmp-viewmodel-state` states the same rule from the state side ("don't derive copy").

## Tests

Pure-JVM, in `shared/src/androidUnitTest/.../library/localization/`, run with
`./gradlew :shared:testDebugUnitTest`: `LocalizerTest` (lookup, substitution,
fallbacks, plural categories), `PluralRulesTest` (table-driven CLDR samples per
language) and `LocalizationJsonValidationTest` (parses, no duplicate keys, every key
has `en`, consistent placeholders, plural shape and category coverage, the expansion
guard).
