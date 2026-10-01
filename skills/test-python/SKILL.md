---
name: test-python
description: "Python test conventions for the @test and @test-low agents: pytest/uv commands, allowed test file patterns, conftest rules, and failure-code mapping. Load when the project has pyproject.toml."
---

# Python — Test Agent Reference

## Commands

| Purpose | Command |
|---------|---------|
| Run tests | `uv run pytest path/to/test_file.py -v` |
| Lint | `uv run ruff check` |

Everything else under `uv run` (shells, `python -c`, `git`, network tools, `rm`/`mv`/`cp`) is denied. `pip`, `uv add`, `uv remove` are denied. Enforced in `test.md` and `test-low.md` frontmatter (keep both in sync).

## Allowed Files

- `**/test_*.py`
- `**/*_test.py`
- `**/conftest.py` (NEW files in new directories only — never modify existing conftest.py)
- `**/test_data/**`
- `**/test_fixtures/**`

## Conventions

- Use pytest (not unittest.TestCase)
- Colocate tests with source code (match the project's existing pattern)
- Use existing fixtures from conftest.py when available
- Use `@pytest.mark.parametrize` for multiple cases of the same behavior
- Use `unittest.mock` only for external services (W&B, Neptune, S3) or slow I/O
- Organize related tests in plain classes (not TestCase subclasses)

## Failure Mapping

- `ImportError` / `ModuleNotFoundError` on the module being tested → `MISSING_BEHAVIOR`
- `AttributeError: module 'X' has no attribute 'Y'` → `MISSING_BEHAVIOR`
- `AssertionError` with actual vs expected values → `ASSERTION_MISMATCH`
- `FixtureLookupError`, `SyntaxError` in test file, collection errors → `TEST_BROKEN`
- `ModuleNotFoundError` on a third-party package → `ENV_BROKEN`
