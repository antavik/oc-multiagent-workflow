---
name: make-go
description: "Go implementation conventions for the @make agent: go build/test/vet/golangci-lint commands, dependency files, generated artifacts, and baseline verification. Load when the project has go.mod."
---

# Go — Make Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Run tests | `go test ./path/to/pkg -run TestName -v` |
| Build | `go build ./...` |
| Vet | `go vet ./...` |
| Format check (list only) | `gofmt -l .` |
| Lint | `golangci-lint run` |

Denied: `go run`, `generate`, `get`, `install`, `mod`, `work`, `clean`, `tool`, `env -w`; `-exec` / `-toolexec` / `-vettool` flags; `gofmt -w` / `-d`; `golangci-lint --fix`. Enforced in `make.md` frontmatter.

`gofmt -l` only lists unformatted files. Fix formatting by hand in files you own.

## Baseline Verification

Run what's configured and applicable:

- `go build ./...`
- `go test ./...` (or the affected packages)
- `go vet ./...`
- `gofmt -l .` — must list no files you touched
- `golangci-lint run` — if configured (`.golangci.yml`)

## Dependency Files

Off-limits without explicit approval: `go.mod`, `go.sum`, `go.work`. Need a new module → stop and request approval (`go get` / `go mod` are denied).

## Generated Artifacts (excluded from File Constraint)

Build cache and test binaries. Never hand-edit generated code (`*.pb.go`, `*_gen.go`, `// Code generated`) — report to caller.

## Conventions

- Match existing package layout, error-wrapping, and naming patterns
- Keep exported API changes within the Integration Contract
- Do not edit `*_test.go` when in TDD mode — report to caller
