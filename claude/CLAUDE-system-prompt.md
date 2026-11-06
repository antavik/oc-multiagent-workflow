# Claude Code Adapter Section

`install-claude.sh` writes into `~/.claude/CLAUDE.md` (between `<!-- Multi-agent-begin -->` / `<!-- Multi-agent-end -->`) the fenced ```markdown blocks of `../agents-system-prompt.md` (translated by `translate.sed`), followed by the block below.

Subagents receive `~/.claude/CLAUDE.md` too.

```markdown
## Multi-Agent Workflow: Claude Code Notes

- `check`, `simplify`, `make`, `test`, `pm` are Claude Code subagents. "Dispatch `x`" = Agent tool with `subagent_type: "x"`; "in parallel" = several Agent calls in ONE message. Wait for results; never predict them.
- Subagents start with a fresh context: pass everything they need (task spec, code snippets, plan, diff) in the prompt.
- Always pass the ABSOLUTE worktree path and tell the subagent to work only inside it.
- "Memory" in the workflow = the memory system available in this session, scoped to the original repo, not the worktree.
```
