# OpenCode -> Claude Code notation. Applied by install-claude.sh (sed -E) to
# installed agent/command/skill texts, multi-agent-workflow.md and the
# agents-system-prompt.md blocks. Originals in the repo are never modified.
# Portable between BSD and GNU sed: no \b, no -i.

# Agent mentions: `@check` -> `check`, bare @check -> check (keeps output templates clean)
s/`@(check|simplify|make|test|pm)`/`\1`/g
s/@(check|simplify|make|test|pm)([^A-Za-z0-9_]|$)/\1\2/g
s/\[@agent\]/[agent]/g

# Tools
s/`linear_/`mcp__linear__/g
s/the `skill` tool/the Skill tool/g
s/the Task tool/the Agent tool/g
s/the main build agent/the main agent/g

# pm also has Jira/Confluence (user-scope `atlassian` MCP, see claude/agents/pm.yaml)
s/agent with Linear MCP for managing/agent with Linear and Atlassian (Jira, Confluence) MCP for managing/
s/Linear MCP tools only/Linear and Atlassian (Jira, Confluence) MCP tools only/

# Paths and memory files. The summary stays out of `.claude/` (protected config dir).
s|inline in ~/\.config/opencode/AGENTS\.md and ~/\.claude/CLAUDE\.md\. Update both|inline in ~/.claude/CLAUDE.md. Update it|
s|~/\.config/opencode/|~/.claude/|g
s|\.opencode/workflow-summary\.md|.workflow-summary.md|g
s/AGENTS\.md, CONVENTIONS\.md/CLAUDE.md, AGENTS.md, CONVENTIONS.md/g

# Per-agent permission rules live in OpenCode frontmatter, which is not installed
s/Bash permissions stay in this file's frontmatter \(only place they are enforced\)\./Bash limits are not enforced by permissions in Claude Code — follow them strictly./g
s/Enforced in `(make|test)\.md` frontmatter\./Not enforced by permissions in Claude Code — follow strictly./g
