---
name: make-swift
description: "Swift implementation conventions for the @make agent: swift build/test, swiftlint, xcodebuild commands, dependency files, generated artifacts, and baseline verification. Load when the project has Package.swift or an .xcodeproj."
---

# Swift — Make Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Build | `swift build` |
| Run tests | `swift test --filter TestName` |
| Lint | `swiftlint lint` / `swift format lint -r .` |
| Xcode build | `xcodebuild build -scheme <Scheme> -destination '<dest>'` |
| Xcode tests | `xcodebuild test -scheme <Scheme> -destination '<dest>'` |

Denied: `swift run`, `package`, `sdk`, `repl`, `swift -*`, `swiftc`, `xcrun`; `--disable-sandbox`; `swiftlint --fix` / `autocorrect`; `swift format format`; `xcodebuild` archive/export. Enforced in `make.md` frontmatter.

`swift format lint` and `swiftlint lint` only report. Fix style issues by hand in files you own.

## Baseline Verification

Run what's configured and applicable:

- `swift build` (SwiftPM) or `xcodebuild build` (Xcode projects)
- `swift test` or `xcodebuild test` — if tests exist and are relevant
- `swiftlint lint` — if `.swiftlint.yml` exists
- `swift format lint -r .` — if `.swift-format` exists

## Dependency Files

Off-limits without explicit approval: `Package.swift` dependencies, `Package.resolved`, `*.xcodeproj/project.pbxproj`, `Podfile` / `Cartfile`. Adding new source files to an Xcode project needs `project.pbxproj` edits — stop and report to caller.

## Generated Artifacts (excluded from File Constraint)

`.build/`, `DerivedData/`, `*.xcresult`

## Conventions

- Match existing architecture, access control, and naming (Swift API Design Guidelines)
- Follow the concurrency model already in use (`async/await`, actors, `@MainActor`)
- Do not edit `Tests/**` when in TDD mode — report to caller
