@~/.codex/AGENTS.md

# Claude Code specifics

- Beads context is injected by the global `bd prime` SessionStart hook in `~/.claude/settings.json`; it also fires after compaction.
- Auto memory is disabled (`autoMemoryEnabled: false`). Use `bd remember` for shared operational facts and repository docs for durable knowledge.
- The in-session task list is allowed for the current turn's checklist; Beads remains the durable state.
- Subagents are defined globally in `~/.claude/agents/`. A project may override one by defining the same name in `.claude/agents/`.
