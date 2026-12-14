# System Prompt Sections for Multi-Agent Workflow

Add these sections to your `~/.config/opencode/AGENTS.md` (or `CLAUDE.md` for Claude Code) to give the main agent context about the workflow.

---

## Git Workflow

> Adapt paths and branch naming to your setup.

```markdown
## Git Workflow

I work in feature branches and git worktrees, never directly on main/master.
If a change seems unrelated to current work, suggest creating a new worktree first.

- **Layout:** Bare clone + worktrees. Run worktree commands from repo root (where `.bare/` lives), not inside a worktree.
- **Worktree dirs:** Always replace `/` with `-` in worktree directory names (branch `user/foo` → dir `user-foo`). The git branch name keeps its slashes.
- **Commits:** Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/).
- **Commit breakdown:** Break work into incremental commits stacked on top of each other. Not too small, not one mega commit: each commit ships a reviewable increment of working code (tree stays green, tests with the code they cover). Prioritize reviewability.
```

## Multi-Agent Workflow

> This summary goes in the system prompt so the main agent knows when and how to use the agents.

```markdown
## Multi-Agent Workflow

Use when: 3+ files, API/schema changes, >30 min work, or cross-cutting concerns.

Steps: Setup (@pm + worktree) -> Plan (with conditional Test Design) -> @check (incl. testability) + @simplify review -> Split for @make -> @test writes failing tests (RED) -> @make implements (TDD: RED→GREEN) -> @check + @simplify review.

Read `~/.config/opencode/docs/multi-agent-workflow.md` for task splitting spec, integration contracts, and example format.
```
