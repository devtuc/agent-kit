# agent-kit

- Files in `home/` are symlinked into the live user configuration (`~/.codex`, `~/.claude`, `~/.gemini/config`), so an edit or a branch switch here takes effect in every project's new sessions.
- Keep the instruction bodies of each agent identical in `home/claude/agents/`, `home/codex/agents/`, and `home/antigravity/agents/`, because the three tools share one set of roles. Model, effort, and tool limits differ per tool.
- `home/codex/AGENTS.md` is shared by all three tools. Put Claude-only rules in `home/claude/CLAUDE.md` and Antigravity-only rules in `home/antigravity/rules/antigravity.md`.
