---
paths:
  - "**/*.swift"
---

# Swift code style

Swift follows [Google's Swift Style Guide](https://google.github.io/swift/), which decides
anything not stated here or in another rule. When to write a comment is `code-comments`;
action and closure names are `ui-conventions`.

## Files and formatting

- One primary type per file, named after it (`MyType.swift`); an extension file is
  `MyType+Description.swift`.
- Indentation is 4 spaces, Xcode's default, not the guide's 2.
- The column limit is 100; `import` lines and unbreakable text such as a URL in a comment
  are exempt.
- No file header comment: delete Xcode's `// Created by …` block.
- An array or dictionary literal with each element on its own line ends every element with
  a comma, the last included.
- A doc comment is `///`, never `/** … */`; any other comment is `//`, never `/* … */`.

## Optionals and force operations

- Force unwrap (`!`), `as!` and `try!` are banned. Where one is justified (a compile-time
  literal, test code), disable the lint rule for that line and say why:

  ```swift
  // Safe: compile-time literal.
  // swiftlint:disable:next force_unwrapping
  let url = URL(string: "https://example.com")!
  ```

- `.swiftlint.yml` enforces the ban: `force_unwrapping` listed in `opt_in_rules` and set to
  `severity: error`, plus `force_cast: error` and `force_try: error`.
- An implicitly unwrapped optional (`var x: T!`) is only for a property the lifecycle
  initializes, and never crosses a layer.
- A presence test that does not use the value compares to `nil` (`if value != nil`), not
  `if let _ = value`.

## Control flow and types

- `guard` for early exits, so the happy path stays flush left.
- A `for` loop whose whole body is one `if` on the element moves the test into `where`:
  `for item in items where item.isEnabled { … }`.
- A pattern binding puts `let` or `var` on each element: `case .foo(let x, let y)`, not
  `case let .foo(x, y)`.
- An extension declaration carries no access level (no `private extension` or
  `public extension`); each member declares its own where it differs from the default.
- Nest a type to express ownership: a flag enum or an error type belongs inside the type it
  serves, instead of carrying the relationship in its name.
