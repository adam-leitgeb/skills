---
paths:
  - "**/*.swift"
---

# SwiftUI patterns

How a view reaches its ViewModel is the binding's: `kmp-swiftui-bridge` in a KMP project,
`ios-viewmodel-state` in a Swift-only app. The View suffix, action names and section order
are `ui-conventions`.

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
- A sub-view that outgrows the screen file gets a sibling file. App-wide pieces that are not
  design-system components live in `Common/`, grouped by kind (`Constants`, `Extensions`,
  `Modifiers`, `Views` such as `BaseScrollView` or `PhoneNumberRow`); design-system components
  live in the project's design library, whose folder in a KMP app is `kmp-swiftui-bridge`'s. Read
  the project's tree before adding a file or folder: feature folders differ per project.

## Errors

- Most errors live in state and render in place: a message the state or a sub-state
  exposes, shown as styled text where the error happened, with no alert modifier.
- A screen-blocking error (failed load, failed purchase) is an alert driven by state:
  a derived optional `errorAlert` (title, optional message), cleared by a dismiss action
  and attached with the project's alert extension in `Common/Extensions/`. The binding
  says whether the message is stored or derived and whether the alert carries its actions
  or the view passes them.
- The dismiss action is guarded (`viewmodel-state`).

## Components and previews

- Spacing and corner radii come from the tokens in `Common/Constants/CGFloat+Spacing.swift`
  and `CGFloat+CornerRadius.swift`, never a literal.
- Buttons and inputs are the design library's components where the project has them; a
  button shows progress through its own loading state. Look in the design library and
  common views before building a component.
- A button's action is a method passed by name, with the label trailing:
  `Button(action: didTapSave) { ... }`. An action that takes more than one step becomes a
  private method, never an inline closure.
- A tappable row gets `.tapWithHighlight(action:)` from `FoshLabsKitSwiftUI` on its content,
  silent unless `.enableHaptics()` follows; a project that still has its own
  `.onTapWithHighlight(action:)` uses that. Never a `Button` with `.buttonStyle(.plain)` and
  `.contentShape`: the modifier carries the press highlight.
- A button tap gives haptic feedback at most once, through the project's haptic helper
  where it has one: a component or modifier that already fires it needs none at the
  call site.
- State-driven animation is `.animation(.easeOut, value: stateProperty)` with
  `.transition(.opacity)`.
- Every view has a `#Preview`, and a named one per variant worth seeing (an error,
  long text, an empty list).
