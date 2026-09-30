---
name: make-python
description: "Python implementation conventions for the @make agent: uv/pytest/ruff/type-check commands, dependency files, generated artifacts, and baseline verification. Load when the project has pyproject.toml."
---

# Python — Make Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Run tests | `uv run pytest path/to/test_file.py -v` |
| Lint | `uv run ruff check .` |
| Type check | `uv run ty check .` or `uv run basedpyright .` |

Everything else under `uv run` (shells, `python -c`, `git`, network tools, `rm`/`mv`/`cp`) is denied. `pip`, `uv add`, `uv remove` are denied. Enforced in `make.md` frontmatter.

## Baseline Verification

Run what's configured and applicable:

- `uv run pytest` — if tests exist and are relevant
- `uv run ruff check .` — if ruff is configured
- `uv run ty check .` — if ty/type checking is configured

## Dependency Files

Off-limits without explicit approval: `pyproject.toml` dependencies, `uv.lock`.

## Generated Artifacts (excluded from File Constraint)

`.pyc`, `__pycache__/`, `.coverage`, `.pytest_cache/`, `.ruff_cache/`

## Conventions

- Match existing style, typing, and docstring patterns in the module
- Do not edit `conftest.py` or test files when in TDD mode — report to caller
