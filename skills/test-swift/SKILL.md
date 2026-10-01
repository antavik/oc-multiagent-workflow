---
name: test-swift
description: "Swift test conventions for the @test and @test-low agents: swift test/xcodebuild commands, allowed test file patterns, Swift Testing vs XCTest, and failure-code mapping. Load when the project has Package.swift or an .xcodeproj."
---

# Swift — Test Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Run tests | `swift test --filter TestName` |
| Build tests only | `swift build --build-tests` |
| Lint | `swiftlint lint` / `swift format lint` |
| Xcode projects | `xcodebuild test -scheme <Scheme> -destination '<dest>'` |

Denied: `swift run`, `package`, `sdk`, `repl`, `swift -*`, `swiftc`, `xcrun`; `--disable-sandbox`; `swiftlint --fix` / `autocorrect`; `swift format format`; `xcodebuild` archive/export. Enforced in `test.md` and `test-low.md` frontmatter (keep both in sync).

## Allowed Files

- `Tests/**/*.swift`
- `**/*Tests/**/*.swift`
- `**/*Tests.swift`
- `Tests/**/Resources/**`

## Conventions

- Match the framework already in use: Swift Testing (`@Test`, `#expect`) preferred; XCTest if the project uses it
- Parameterize with `@Test(arguments:)`
- Tests live in the package's `Tests/` target
- Mock via protocol fakes defined in the test target; only for external services or slow I/O

## Failure Mapping

- `cannot find 'X' in scope`, `has no member 'Y'`, `no such module` for the target module → `MISSING_BEHAVIOR`
- `#expect` / `XCTAssert*` failure with values → `ASSERTION_MISMATCH`
- Compile error in the test file itself → `TEST_BROKEN`
- Missing toolchain/SDK, unresolved package dependency → `ENV_BROKEN`
