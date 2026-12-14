# Claude Code Adapter

Runs the OpenCode workflow in [Claude Code](https://code.claude.com) **without changing the original agent, command, skill, or doc files in this repo**. Everything Claude-Code-specific lives in this directory; `install-claude.sh` assembles the installed files and translates OpenCode notation on the way.

```bash
./install-claude.sh --dry-run      # preview
./install-claude.sh                # install into ~/.claude
./install-claude.sh -d /tmp/cc-test # install elsewhere (for inspection; runtime paths assume ~/.claude)
```

Requires `gh` and the Linear MCP (see below).

## How the files are built

| Source (unchanged) | Overlay (this dir) | Installed to |
|---|---|---|
| `agents/<name>.md` | `agents/<name>.yaml` | `~/.claude/agents/<name>.md` |
| `commands/<name>.md` | `commands/<name>.yaml` | `~/.claude/commands/<name>.md` |
| `skills/<name>/SKILL.md` | — | `~/.claude/skills/<name>/SKILL.md` |
| `multi-agent-workflow.md` | — | `~/.claude/docs/multi-agent-workflow.md` |
| `agents-system-prompt.md` blocks | `CLAUDE-system-prompt.md` (Claude Code notes) | marker block in `~/.claude/CLAUDE.md` |

Installed agent/command file = `---` + `name` + original `description:` line + overlay YAML + `---` + original body. The OpenCode frontmatter is dropped because Claude Code does not understand it (`mode`, `temperature`, `tools` maps, `permission`, `agent`, `subtask`).

Every installed text (descriptions, bodies, skills, doc, `CLAUDE.md` blocks) goes through [`translate.sed`](translate.sed):

| OpenCode | Installed as |
|---|---|
| `` `@check` ``, `@make`, … | `` `check` ``, `make`, … (subagent names) |
| `linear_get_issue`, … | `mcp__linear__get_issue`, … |
| the `skill` tool / the Task tool / the main build agent | the Skill tool / the Agent tool / the main agent |
| `.opencode/workflow-summary.md`, `~/.config/opencode/` | `.workflow-summary.md` (kept out of the protected `.claude/` dir), `~/.claude/` |
| `pm` description / "Linear MCP tools only" | also names Atlassian (Jira, Confluence), so Jira/Confluence requests get routed to `pm` |
| `AGENTS.md, CONVENTIONS.md` | `CLAUDE.md, AGENTS.md, CONVENTIONS.md` |
| "Enforced in `make.md` frontmatter" / "Bash permissions stay in this file's frontmatter…" | "Not enforced by permissions in Claude Code — follow strictly" |

New OpenCode-only wording in an original → add a rule to `translate.sed`. Check with `./install-claude.sh -d /tmp/cc-test && grep -rn -E '@(check|simplify|make|test|pm)|opencode' /tmp/cc-test`.

## Translation choices

| OpenCode | Claude Code |
|---|---|
| `@check`/`@simplify`: gpt-5.3-codex, no write/edit/bash | `model: opus`, `tools: Read, Grep, Glob, WebFetch, WebSearch` |
| `@make`/`@test`: qwen, write/edit/bash | `model: sonnet`, `tools: Read, Write, Edit, Grep, Glob, Bash, Skill` |
| `@pm`: cheap model, `linear_*` only, `linear_delete_*` denied | `model: haiku`, `tools: Read, Glob, Grep, mcp__linear__*, mcp__atlassian__*` (Jira/Confluence via the user-scope `atlassian` server, `ghcr.io/sooperset/mcp-atlassian`), PreToolUse hook denies Linear and Atlassian delete tools |
| `permission.bash` / `permission.skill` per agent | **Not enforced.** Claude Code has no per-agent command/skill rules; global `settings.json` applies. The installed texts state the limits as instructions |
| Linear MCP disabled globally, enabled only for `@pm` | Linear defined inline in `pm`'s `mcpServers`, so it connects only for that subagent |
| `/workflow` `agent: build` | runs in the main session; `disable-model-invocation: true` so it only runs when you type it |
| `/review` `subtask: true` | dropped — it must stay in the main session to dispatch both reviewers in parallel |
| Global `permission` in `opencode.json` | `settings.example.json` (merge into `~/.claude/settings.json` by hand) |

**Model and effort survive reinstalls.** If an installed agent or command already has `model:` or `effort:` in its frontmatter (set by hand or via `/agents`), the installer keeps it and drops the overlay's value for that key; it prints `keep <file>: …` for each. The overlay values apply only on first install, or to all files with `./install-claude.sh --reset-models`. To make a choice the repo default, put it in `claude/agents/<name>.yaml`.

Model diversity for reviewers is weaker than in OpenCode (all Anthropic models). Point `check`/`simplify` `model:` at another provider only if you run Claude Code through a gateway that offers one.

## Setup

1. `./install-claude.sh`
2. Merge `claude/settings.example.json` into `~/.claude/settings.json`. It mirrors the OpenCode global rails (`Bash` allowed by default; `rm -rf`, `sudo`, force-push denied — best-effort prefix matching, `rm -fr` or `/bin/rm` slip through; `git push`, `pip/npm install`, `docker` ask; `.env` reads and lockfile edits denied). Note Claude Code deny rules have no exceptions, so `.env.example` is blocked too.
3. Linear: the `pm` agent connects to `https://mcp.linear.app/mcp` on first use and asks you to authenticate. If OAuth for the subagent-scoped server misbehaves, register it once with `claude mcp add --transport http -s user linear https://mcp.linear.app/mcp`, authenticate via `/mcp`, and in `claude/agents/pm.yaml` replace the inline `- linear: {…}` entry with `- linear`, then reinstall. Check real tool names with `/mcp` (expected `mcp__linear__get_issue`, …).
4. Jira/Confluence: `pm` reuses a user-scope MCP server named `atlassian` (`ghcr.io/sooperset/mcp-atlassian`); the `claude mcp add` command is in `claude/agents/pm.yaml`. Don't use it? Remove `- atlassian` and `mcp__atlassian__*` from `pm.yaml` and the two Atlassian rules from `translate.sed`. The delete-deny hook only covers `pm`; the same server in the main session keeps its delete tools.
5. `gh auth login`
6. Restart Claude Code, `cd` to the bare repo root and run `/workflow AAA-123` (or `/review`).

### Fire-and-forget

Claude Code prompts for permissions the settings don't cover, which would stall an unattended run. Start the session with a mode that doesn't prompt for routine work, e.g. `claude --permission-mode acceptEdits` (plus the Bash allow in step 2) or auto mode. For a desktop notification when the run ends, add a `Stop` or `Notification` hook (e.g. `osascript -e 'display notification "workflow done" with title "Claude Code"'`).

## Updating

Edit originals (`agents/`, `commands/`, `skills/`, `multi-agent-workflow.md`) as before — both `install-opencode.sh` and `install-claude.sh` pick them up. Edit `claude/` only for Claude-Code-specific settings. Re-run the installer after any change.

## Known gaps

- `make`/`test` bash and skill limits (no git, no dependency changes, no network, language-skill allowlists) are instructions only. With the example settings (`Bash` allowed globally) nothing stops a subagent from running `git commit` or `pip install`; only the global deny/ask rules apply.
- The `test` file gate stays an orchestrator step (as in OpenCode); Write/Edit are not path-restricted per agent.
