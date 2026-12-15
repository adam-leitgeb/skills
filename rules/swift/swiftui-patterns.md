---
paths:
  - "**/*.swift"
---

# SwiftUI patterns

In a KMP project, how a view reaches the shared ViewModel is `kmp-swiftui-bridge`.
Formatting is `swift-code-style`; the View suffix, action names and section order are
`ui-conventions`.

## Screen structure

- A screen is a top-level `View` that owns the ViewModel and lifecycle, and a
  `private struct Content` that renders state. Nothing else in the file touches the
  ViewModel.
- `Content` takes the state, plus one closure per action when the state carries no
  callbacks. It never reaches into the ViewModel.
- Every UI decision derives from state: conditionals read state properties, and
  enabled or disabled comes from a derived property, never a stored flag.
- Conditional pieces are `@ViewBuilder` private computed properties. A block longer
  than a screen, or any repeated row, becomes a private view.
- A feature is `Features/{FeatureName}/{FeatureName}View.swift`, with a sibling file for
  a sub-view that outgrows it. Shared pieces live in `Common/` (constants, extensions,
  styles, views). Read the project's tree before adding a folder.

## Errors

- Most errors live in state and render in place: a message field on the state or a
  sub-state, shown as styled text where the error happened, with no alert modifier.
- A screen-blocking error (failed load, failed purchase) is an alert driven by state:
  a derived optional `errorAlert` (title, optional message, actions), cleared by a
  dismiss action. The top-level view attaches the project's extension:
  `.alert(error:onClose:)` for a bare message with a Close button, `.alert(_:onClose:)`
  for an alert model.
- The ViewModel's dismiss action checks that the error is still present: tapping an
  alert button also fires `onClose`, and an unguarded dismiss clobbers a retry in flight.

## Components and previews

- Spacing and corner radii come from the project's tokens (`.spacingBasicXXXXXS` to
  `.spacingBasicXXL`, `.cornerRadiusM`, `.cornerRadiusL`), never a literal.
- Buttons and inputs are the design library's components where the project has them; a
  button shows progress through its own loading state. Look in the design library and
  common views before building a component.
- A tappable row gets `.onTapWithHighlight(action:)` on its content, not a `Button`
  with `.buttonStyle(.plain)` and `.contentShape`: the modifier carries the press
  highlight.
- A tap gives `UIImpactFeedbackGenerator` feedback once: a component or modifier that
  already fires it needs none at the call site.
- State-driven animation is `.animation(.easeOut, value: stateProperty)` with
  `.transition(.opacity)`.
- Every view has a `#Preview`, and a named one per variant worth seeing (an error,
  long text, an empty list).
