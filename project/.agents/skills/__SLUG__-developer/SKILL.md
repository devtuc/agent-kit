---
name: __SLUG__-developer
description: Plan, implement, verify, and review __PROJECT__ features, bug fixes, and refactors. Use for feature specs and implementation plans, implementation work, and __PROJECT__ code review; no separate approved spec is required.
---

# __PROJECT__ Developer

Read [the shared workflow](../../../docs/AGENT_WORKFLOW.md) once. Load additional docs from its context map only for the affected behavior.

<!-- Framework add-on: if this project uses a framework skill (for example aspnet-core), add:
"For framework implementation, load the `<framework>` skill once, then only its applicable references. Apply these project constraints where its generic defaults differ: ..." -->

## Planning and specs

Use this section when the request is a specification, an implementation plan, or a change that needs design decisions. Routine fixes need no spec.

1. Inspect the relevant implementation, callers, and tests. Distinguish existing behavior from the requested outcome.
2. Define observable acceptance criteria and the smallest coherent change. Preserve documented compatibility unless the request authorizes changing it.
3. Identify affected modules, contracts, authorization, persistence, configuration, and operational effects. Include only applicable areas.
4. For substantial work, split implementation into independently verifiable slices with dependencies and completion criteria.

Plans name concrete code locations and test commands after inspecting them. A planning-only request produces a plan, not application or test changes.

## Implementation workflow

1. Inspect the requested behavior, relevant code, callers, and tests; identify the existing pattern and a verifiable completion condition.
2. Implement the smallest coherent change.
3. Add regression coverage for changed behavior at the smallest useful layer.
4. Update affected durable docs, inspect the diff, and run focused verification.
5. Report behavior, verification results, and material gaps.

## Project rules

<!-- Conditional rules that apply only to this codebase: persistence/migrations, configuration, error handling, formatting authority, test locations. Keep to what an agent would otherwise get wrong. -->

## User-facing documentation

Before writing or reviewing Help guides, end-user or integrator READMEs, or API reference prose, read [the writing rules](references/guide-writing.md).

## Review

When reviewing changes, select context by the changed area and use [the review checklist](references/review-checklist.md) for applicable risk areas. For review-only requests, leave source files unchanged.
