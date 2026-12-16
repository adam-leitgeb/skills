---
paths:
  - "**/*.swift"
---

# Swift code style

Swift follows [Google's Swift Style Guide](https://google.github.io/swift/), which includes
Apple's API Design Guidelines and decides anything not stated here or in another rule. When
to write a comment is `code-comments`; action and closure names are `ui-conventions`.

SwiftLint enforces the mechanical part. Where the project has a `.swiftlint.yml`, run
`swiftlint lint --config <path to it> <changed files>` after changing Swift and fix what
it reports; without `--config` a run from another folder drops the base without saying so.
That file inherits the synced base through `parent_config:`, pointing at
`.claude/lint/swiftlint-base.yml`; project paths and custom rules go in it, not in the base.

## Files and formatting

- One primary type per file, named after it (`MyType.swift`); an extension file is
  `MyType+Description.swift`.
- Indentation is 4 spaces, Xcode's default, for blocks and continuation lines alike: the
  guide's +2 is +4.
- The column limit is 120, not the guide's 100; `import` lines, generated code and
  unbreakable text such as a URL in a comment are exempt.
- No `// Created by …` header from Xcode's template; a license or generated-file header
  stays.
- An array or dictionary literal that spans lines closes its bracket on a line of its own
  and ends every element with a comma, the last included.
- A doc comment is `///`, never `/** … */`; any other comment is `//`, never `/* … */`.

## Optionals and force operations

- Force unwrap (`!`), `as!` and `try!` are banned. Where one is justified (a compile-time
  literal, test code), disable the lint rule for that line and say why:

  ```swift
  // Safe: SF Symbol name literal.
  // swiftlint:disable:next force_unwrapping
  let image = UIImage(systemName: "star")!
  ```

- An implicitly unwrapped optional (`var x: T!`) is only for a property the view or test
  lifecycle initializes (`@IBOutlet`, `setUp()`), and never crosses a layer.
- A presence test that does not use the value compares to `nil` (`if value != nil`), not
  `if let _ = value`.

## Control flow and types

- `guard` for early exits; keep the happy path flush left.
- A `for` loop whose whole body is one `if` on the element moves the test into `where`:
  `for item in items where item.isEnabled { … }`.
- A pattern binding hoists `let` or `var` in front of the pattern, unlike the guide:
  `case let .foo(x, y)`, not `case .foo(let x, let y)`.
- An extension may carry an access level (`private extension`), which the guide forbids.
- Nest a type to express ownership: a flag enum or an error type belongs inside the type it
  serves, instead of carrying the relationship in its name.
