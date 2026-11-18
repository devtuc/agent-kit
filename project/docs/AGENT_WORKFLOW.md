# Agent Coding Workflow

Shared working guidance for project skills and coding agents. Read this guide once per task, then load only relevant references.

## Scope and decisions

User instructions take precedence over repository conventions, subject to the host's higher-priority instructions and execution permissions. A clear implementation request authorizes the necessary local implementation, tests, and documentation; it does not require a separate specification or approval ceremony.

Proceed with reasonable, reversible choices and state material assumptions. When docs disagree, inspect the implementation, tests, and focused contract. Correct demonstrably stale guidance within scope. Do not silently change a public contract to match incidental code drift. Ask only when an unresolved choice materially affects behavior, compatibility, data safety, or authorization; continue independent work meanwhile.

Inspect the worktree before editing and preserve unrelated changes. A coding request alone does not authorize deployment, production data changes, or outbound actions against external systems.

## Context map

| Task concern | Read or inspect |
| --- | --- |
| Small fix | Relevant implementation, callers, and nearest tests |
| Architecture decision | <!-- structure/overview docs --> |
| External contract (API, wire format) | <!-- contract docs and client code --> |
| Persistence | <!-- models, migrations --> |
| Configuration/secrets | <!-- settings, env templates; never print secret values --> |
| Scheduling/scope | <!-- roadmap, milestones, active spec --> |
| Code review | [Review checklist](../.agents/skills/__SLUG__-developer/references/review-checklist.md) |
| User-facing documentation | [Writing rules](../.agents/skills/__SLUG__-developer/references/guide-writing.md) |

Code and tests establish implemented behavior; focused durable docs describe supported contracts. Roadmaps describe intent and delivery status, not permission to expand the user's task.

## Delegation model

The generic agents (`researcher`, `implementer`, `doc-writer`, `tester`, `reviewer`) and the delegation policy are defined in the user-level agent configuration. Project-specific rules:

- Name the applicable skill when delegating.
- Delegate user-facing documentation (<!-- Help guides, integrator READMEs, API reference prose -->) to `doc-writer` with the `__SLUG__-developer` skill and its [writing rules](../.agents/skills/__SLUG__-developer/references/guide-writing.md).
- A `tester` follows this workflow's verification and environment-safety rules.
- Review-worthy areas for this project: <!-- auth, contracts, migrations, ... -->

## Stable implementation boundaries

<!-- Ownership per directory/package, dependency direction, compatibility contracts. -->

## Local verification

<!-- Interpreter/SDK selection, focused test command, build/check commands, prerequisites. -->

Test settings are not proof that a configured database, storage account, or external endpoint is disposable. Inspect target identity without exposing credentials before operations that can mutate external state. Report environmental failures separately from code failures.

## Completion and documentation

Inspect the final diff, run applicable checks, and report observable changes, verification results, and material gaps. Documentation-only edits need content/link/format checks, not an application test suite. Update the focused durable docs when behavior changes.
