# __PROJECT__ Agent Instructions

<!-- One or two sentences: what the system is and its main integrations. -->

Personal workflow rules (Beads task lifecycle, delegation, git) are global; this file holds project context only.

## Start

Read `docs/AGENT_WORKFLOW.md` once per task for scope decisions, context routing, environment safety, and verification.

A clear implementation request authorizes local implementation, tests, and documentation; it does not authorize deployment, production data changes, or outbound actions against external systems.

## Boundaries

<!-- 3-6 bullets: compatibility contracts that must not break and ownership rules the code does not show, each with its reason. Omit the stack and folder structure; agents read those from the code. -->
- 

## Skills

Skills live in `.agents/skills/` (Codex, Antigravity) and are linked as `.claude/skills/` (Claude Code).

| Work | Skill |
| --- | --- |
| Feature spec, implementation plan, implementation, fix, refactor, review checklist, user-facing documentation | `__SLUG__-developer` |

When delegating, name the applicable skill in the task.

## Verify

<!-- Exact commands for the focused tests and for the full suite, plus interpreter/SDK and required services. Details go in docs/AGENT_WORKFLOW.md. -->
