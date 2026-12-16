---
paths:
  - "**/localization.json"
  - "**/*Strings*.kt"
  - "**/*Strings*.swift"
  - "**/library/localization/**"
---

# Localization (KMP)

This is the pipeline of a project that has `shared/src/commonMain/resources/localization.json`.
A project without that file hand-writes its `XxxStrings` objects: add copy the way they do.
How state stores copy is `kmp-viewmodel-state`; that copy is never a literal is `ui-conventions`.

```json
{
  "profile.title": { "en": "Your profile", "pl": "Twój profil" },
  "profile.item_count": {
    "en": { "one": "%1$d item", "other": "%1$d items" },
    "pl": { "one": "%1$d pozycja", "few": "%1$d pozycje", "many": "%1$d pozycji" }
  }
}
```

- App copy is authored once, in that JSON, for both platforms, with no third-party library;
  `.xcstrings` and `strings.xml` hold only what the OS itself renders (a permission prompt, the
  app name). The `generateLocalization` Gradle task generates the `XxxStrings` objects into the
  build folder; never edit or commit one.
- The JSON ships as an Android asset and, on iOS, through the "Copy KMP Resources" build phase.
- The JSON is a flat object keyed by the full dotted key. A value maps each language code to a
  string or, for a plural, to an object of CLDR category (`zero`, `one`, `two`, `few`, `many`,
  `other`) to string.
- `en` is required on every key and is the runtime fallback. Give a key every language the file
  uses: a validation test fails on a gap.
- A key has the same shape in every language, and a plural key's `en` always has `other`.
- A key is `<namespace>.<element_path>`: lowercase ASCII, `.`-separated, snake_case segments.
- The namespace selects the package and object through `localizationNamespaces` in
  `shared/build.gradle.kts`: a new namespace needs an entry there or the build fails. A feature's
  namespace is its folder name (`kmp-architecture`).
- The remaining segments become a lowerCamelCase function: `profile.list.add_button` is
  `ProfileStrings.listAddButton()` in Kotlin and `ProfileStrings().listAddButton()` in Swift,
  generated on the next Gradle build or sync.
- Placeholders are positional: `%1$s` is a `String` parameter, `%1$d` an `Int`, `%%` a literal
  percent. Substitution is plain text, with no locale-aware number formatting.
- A plural key's first placeholder is `%1$d`, the count that selects the category. Placeholders
  match across every category and language of a key.
- The build fails on an element path that starts with a digit, on two keys that give one function
  name in an object, and on a Kotlin keyword as a function name.
- Logic that chooses between accessors (a `title()` picking one of two) belongs on the type that
  chooses, never in a generated object.
- A state field that holds copy is a plain `String`, never an `XxxStrings` type.
- A stored default resolves once, at construction (a getter on every read), so state built during
  startup can resolve before the string map loads: check that order when a raw key shows at runtime.
- A new language needs a `pluralCategory` branch and its primary subtag in `pluralLanguages`
  (`library/localization/PluralRules.kt`), a `PluralRulesTest` row of CLDR sample data, and on
  each plural key every category its rules can produce. A test fails on a language without a
  branch, which would get `other` for every count. The project's `docs/localization.md`, where
  it has one, lists its own further steps.
- `LocalizationJsonValidationTest`, `LocalizerTest` and `PluralRulesTest` guard the JSON, the
  resolver and the plural rules; run them with `./gradlew :shared:testDebugUnitTest`.
