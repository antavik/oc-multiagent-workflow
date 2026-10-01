---
name: test-go
description: "Go test conventions for the @test and @test-low agents: go test/vet/golangci-lint commands, allowed test file patterns, table-driven style, and failure-code mapping. Load when the project has go.mod."
---

# Go — Test Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Run tests | `go test ./path/to/pkg -run TestName -v` |
| Vet | `go vet ./...` |
| Format check (list only) | `gofmt -l .` |
| Lint | `golangci-lint run` |

Denied: `go run`, `generate`, `get`, `install`, `mod`, `work`, `clean`, `tool`, `env -w`; `-exec` / `-toolexec` / `-vettool` flags; `gofmt -w` / `-d`; `golangci-lint --fix`. Enforced in `test.md` and `test-low.md` frontmatter (keep both in sync).

## Allowed Files

- `**/*_test.go`
- `**/testdata/**`

## Conventions

- Standard `testing` package
- Table-driven tests with `t.Run` for multiple cases of the same behavior
- `_test.go` colocated with source
- Fixtures in `testdata/`
- Use `testify` only if already in `go.mod`
- Mock via small interfaces/fakes defined in the test file; only for external services or slow I/O

## Failure Mapping

- `undefined: X`, `no required module provides package` for the target package → `MISSING_BEHAVIOR`
- `got ... want ...` / `t.Errorf` value mismatch → `ASSERTION_MISMATCH`
- Syntax error in `_test.go`, unused import/variable in test → `TEST_BROKEN`
- Missing third-party module, toolchain not installed → `ENV_BROKEN`
