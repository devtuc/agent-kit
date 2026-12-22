---
trigger: always_on
---

# Antigravity specifics

- Shared personal instructions are loaded from `~/.gemini/config/AGENTS.md` (symlinked to `agent-kit/home/codex/AGENTS.md`).
- Beads context is injected at session start by the global `beads-prime` `SessionStart` hook in `~/.gemini/config/hooks.json`. Run `bd prime` manually if Beads context is missing or stale (for example after `/compact`).
- The in-session step checklist (`update_steps`) is allowed for the current turn's checklist; Beads remains the durable state.
- Subagents are defined globally in `~/.gemini/config/agents/`. A project may override one by defining the same name in `.agents/agents/`.
- Subagent models use Antigravity tiers (`researcher`: `flash`, `implementer` and `tester`: `inherit`, `reviewer` and `doc-writer`: `pro`). Subagents using `inherit` run at the main session's active model and effort; run the orchestrator at High effort when delegating implementation or testing.
- Use standard subagents (`invoke_subagent`) for normal delegation; never start a `/swarm` session unless explicitly requested. When the user starts a `/swarm` session, pin explicit models per role as appropriate (top reasoning tier for `reviewer` and `doc-writer`, Neon for `implementer` and `tester`, Flash for `researcher`).
