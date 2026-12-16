# Code comments

- Write no comment by default: declarations, structure and architecture carry the meaning.
- A comment goes only where the code cannot carry it: non-obvious business logic, or atypical
  UI code such as a workaround or a platform quirk. It says why, never what.
- This covers the code you write or change: there, rename or restructure instead of commenting.
  It is no license to strip comments or rename in code you were not asked to touch.
- Comments in the code snippets of skills and rules are for teaching: copy one into real code
  only when it marks a justified why.

## Doc comments (KDoc, `///`)

- Swift, where the default is `internal`: every `open` or `public` declaration, and every open
  or public member of one, gets a doc comment (Google's Swift Style Guide, `swift-code-style`).
- Kotlin, where the default is `public`: only a deliberate API gets one, a library module's
  surface built for callers outside it. App code public by default is not one, though iOS
  shows it in Xcode Quick Help: a shared module's ViewModels, UseCases, repositories, `library/`.
- A required doc comment says what the signature cannot. One that restates the name is noise:
  fix the name.
- Every other declaration holds to the no-comment default: signature and naming carry the
  contract, and a doc comment goes only where they cannot.

## Not covered

Keep writing these where another rule or skill calls for them:

- `// MARK: -` section markers.
- `TODO`s a scaffolding workflow plants (`new-kmp-feature`): those the request leaves open stay
  and are listed in its report.
- Machine directives and provenance: generated-file headers (`// GENERATED — do not edit`),
  lint suppressions, license headers.
- A rationale another rule requires, such as the test-placement doc comment in
  `android-unittest-structure`.
