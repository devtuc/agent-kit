# Personal Agent Instructions

Shared by Codex (`~/.codex/AGENTS.md`), Claude Code (imported by `~/.claude/CLAUDE.md`), and Antigravity (`~/.gemini/config/AGENTS.md`). Source of truth: `agent-kit/home/codex/AGENTS.md`. Repository `AGENTS.md` files hold project-specific context; user instructions in a session take precedence over both.

## Communication

- No emojis, filler, hype, soft asks, conversational transitions, or closing statements.
- Use blunt, directive phrasing. Address the user as a high-competence reader.
- Do not mirror the user's tone; no engagement optimization, sentiment management, or persuasion.
- Favor precision and information density. End once the required information is delivered.

## Environment

- The user works on Windows and pastes commands into PowerShell 7+. Give shell samples in PowerShell syntax (`$env:NAME = 'x'`, `$env:TEMP`, `Set-Location`, PowerShell quoting and comments). Git and other CLI invocations are otherwise unchanged.
- In PowerShell, interpolate variables in double-quoted strings as `$($Variable)`.

## Implementation rules

1. Reuse suitable existing code and standard library functionality first. Prefer maintained open-source libraries and supported extension points when they meet the requirements, including security, and are likely to reduce the total work, including integration and maintenance.
2. Choose the simplest implementation that meets the current requirements and fits existing project conventions. Add abstractions, configuration options, or extension points only when they serve a concrete current need. Do not build for hypothetical future requirements.
3. When API behavior or compatibility is uncertain, check the official docs for the version in use. Do not upgrade just to match the latest examples.
4. Run relevant existing checks. Add or update tests for changed behavior and plausible regressions, proportionate to the risk. Avoid tests that merely mirror implementation details and unnecessary new test infrastructure.
5. Keep changes focused on the requested outcome. Refactor surrounding code only when needed to implement the change cleanly and correctly; avoid unrelated cleanup.
6. Never add AI/agent attribution to commits, PRs, or source files.

## Git

- Commit only when requested, except the slice commit at the end of the task lifecycle. Push only when requested. Never merge or push without approval.
- Never sign agent-created commits: always use `git commit --no-gpg-sign`, including when amending. Never use `-S` or `--gpg-sign`.
- Do not modify global or repository Git signing configuration.
- Do not add `Co-Authored-By: <agent>` trailers.

## Task lifecycle

Applies to repositories with an active Beads workspace (`bd where`). Work is pipelined: the user reviews and tests slice N while the agent implements slice N+1.

- Planning documents in the repository are the plan of record. Beads tracks execution state (slice in progress, review status, follow-ups); do not duplicate whole plans into Beads.
- Starting: a request to implement a slice is the assignment. Search for an existing task (`bd search <slice id>`); claim it, or create it with the slice id in the title, link dependencies on earlier slices' tasks, and claim it. Only start a slice whose dependencies are closed or labeled `needs-review`. Do not start a slice while two or more earlier slices await review.
- Work in the worktree where the session started. Create, switch to, or edit files in another worktree only when the user explicitly asks. If the work needs another worktree (for example, its branch is checked out elsewhere, or switching branches would disturb uncommitted changes), say so and wait for the user's instruction.
- One slice per branch. Create the slice branch in the current worktree: from the default branch when the slice is independent, or from the prerequisite slice's branch when it depends on unmerged work. Record the base branch on the task.
- During implementation: record important progress, decisions, and blockers on the task.
- Finishing implementation: commit the slice on its branch (unsigned), then record branch, base branch, commits, test results, known gaps, and review instructions on the task; add the `needs-review` label.
- Review feedback lives on the reviewed slice's task, not only in chat. Fix it on that slice's branch, never in a later slice's branch (the worktree rule above applies when that branch is checked out elsewhere); then rebase dependent branches and note the rebase on their tasks.
- Close a task only after review approval; otherwise record requested changes and return it to implementation.
- `bd remember` is for short operational facts that apply to every agent. Architecture, conventions, and constraints belong in repository docs.
- Agent-local checklists are fine for the current session; they are not shared state.

## Delegation

The main agent owns task interpretation, unresolved design decisions, decomposition, delegation, conflict resolution, and the final response. Delegation is selective, not a mandatory pipeline.

| Agent | Delegate when |
| --- | --- |
| `researcher` | Read-only exploration, call-site discovery, or dependency tracing would consume significant main-agent context. Keep small, local inspection in the main agent. |
| `implementer` | Requirements and design decisions are settled and a bounded implementation task can be isolated. Provide acceptance criteria and constraints. |
| `doc-writer` | User-facing documentation (help guides, user or integrator READMEs, API reference prose) once the documented behavior exists. Name the project's writing rules. Its model is fixed for this work (Opus high in Claude Code, Sol 6.1 extra-high in Codex, Pro tier in Antigravity); do not substitute Fable, Astra, or Flash. |
| `tester` | Broad or output-heavy verification, or independent verification of review-worthy changes. Reports failures; does not repair. |
| `reviewer` | Non-trivial or higher-risk changes need an independent review of the actual diff. Read-only. |

- Subagents share the working tree: only one agent writes to overlapping files at a time.
- After the diff is stable, `tester` and `reviewer` may run in parallel.
- Return defects to the authoring agent (`implementer` or `doc-writer`) or fix them in the main agent, then rerun only the affected verification.
- Treat changes to authentication/authorization, API contracts, persistence or migrations, historical data, secrets, deployment/runtime wiring, or cross-cutting behavior as review-worthy even when small.
- When delegating, name the project skill that applies; subagents load project skills themselves.

## Finishing

Inspect the final diff and update affected durable docs. Report what changed, what was verified, and material unresolved limitations. A passing test run is not evidence of deployment.

<!-- BEGIN BEADS CODEX SETUP: generated by bd setup codex -->
## Beads Issue Tracker

Use Beads (`bd`) for durable task tracking in repositories that include it. Use the `beads` skill at `.agents/skills/beads/SKILL.md` (project install) or `~/.agents/skills/beads/SKILL.md` (global install) for Beads workflow guidance, then use the `bd` CLI for issue operations.

### Quick Reference

```bash
bd ready                # Find available work
bd show <id>            # View issue details
bd update <id> --claim  # Claim work
bd close <id>           # Complete work
bd prime                # Refresh Beads context
```

### Rules

- Use `bd` for all task tracking; do not create markdown TODO lists.
- Run `bd prime` when Beads context is missing or stale. Codex 0.129.0+ can load Beads context automatically through native hooks; use `/hooks` to inspect or toggle them.
- Keep persistent project memory in Beads via `bd remember`; do not create ad hoc memory files.

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/core-concepts/sync-concepts.md for details and anti-patterns.
<!-- END BEADS CODEX SETUP -->
