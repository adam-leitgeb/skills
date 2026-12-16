---
paths:
  - "**/*.swift"
---

# Swift code style

Swift follows [Google's Swift Style Guide](https://google.github.io/swift/), which includes
Apple's API Design Guidelines and decides anything not stated here or in another rule. When
to write a comment is `code-comments`; action and closure names are `ui-conventions`.

## SwiftLint

- SwiftLint checks the mechanical part. Where the project has a `.swiftlint.yml`, run
  `swiftlint lint --config <path to it> <changed files>` after changing Swift and fix what
  it reports; without `--config` a run from another folder drops the base without saying so.
- That file inherits the synced base through `parent_config:`, pointing at
  `.claude/lint/swiftlint-base.yml`; project paths and custom rules go in it, not in the base.
- Lint flags two over-long lines the guide exempts: an `import`, and a `//` comment holding
  a token that cannot be split, such as a path. Put `// swiftlint:disable:next line_length`
  above such a line, with no reason, instead of breaking it; wrap every other long line.

## Differences from the guide

- Force unwrap (`!`), `as!` and `try!` are banned. Where one is justified (a compile-time
  literal, test code), disable the lint rule for that line and say why:

  ```swift
  // Safe: SF Symbol name literal.
  // swiftlint:disable:next force_unwrapping
  let image = UIImage(systemName: "star")!
  ```

- Indentation is 4 spaces, Xcode's default, for blocks and continuation lines alike: the
  guide's +2 is +4.
- The column limit is 120, not 100.
- A pattern binding hoists `let` or `var` in front of the pattern: `case let .foo(x, y)`,
  not `case .foo(let x, let y)`.
- An extension may carry an access level (`private extension`).

## Other conventions

- One primary type per file, named after it (`MyType.swift`); an extension file is
  `MyType+Description.swift`.
- No header block from Xcode's template (file name, project, `Created by …`, copyright
  line); a license or generated-file header stays.
- An array or dictionary literal that spans lines closes its bracket on a line of its own
  and ends every element with a comma, the last included.
- An implicitly unwrapped optional (`var x: T!`) is only for a property the view or test
  lifecycle initializes (`@IBOutlet`, `setUp()`), and never crosses a layer.
- Nest a type to express ownership: a flag enum or an error type belongs inside the type it
  serves, instead of carrying the relationship in its name.
