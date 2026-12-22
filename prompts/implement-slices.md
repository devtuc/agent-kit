# Implement slices from a plan

Copy a prompt, replace the `<...>` parts, and delete the lines that don't apply.

The commit message format and the review document come from "Slice delivery" in the project's developer skill. If the skill has no such section, copy it from [the template](../project/.agents/skills/__SLUG__-developer/SKILL.md) first.

In Codex, start the prompt with `$<slug>-developer` instead of `/<slug>-developer`.

## One slice

```text
/<slug>-developer Implement slice <SXX> from @<path to plan>.

Done means: the slice meets its acceptance criteria in the plan, and every changed behavior has a test that fails without the change.

Branch: create the slice branch from <base branch>.

Use subagents for implementation, testing, and review where they help.
```

## Several slices

```text
/<slug>-developer Implement slices <SXX-SYY> from @<path to plan>, in order.

Done means: each slice meets its acceptance criteria in the plan, and every changed behavior has a test that fails without the change.

Branches: one per slice, stacked. Start the first from <base branch>; base each later slice on the previous one.

Run the full test suite once per slice, before its commit.

You may start a slice while two or more earlier slices await review.

Use subagents for implementation, testing, and review where they help.
```

The line about slices awaiting review is needed for three or more slices, because the global task lifecycle otherwise stops the run after the second one.

## Checks

Tests can pass while the feature is broken. Add this when the result can be exercised for real, and name the check:

```text
Before finishing each slice, check the result the way a user would: <command, page, or request, and the expected result>. Use test data only.
```

For a migration or another risky change, add:

```text
This change is risky: check as much as you need to, including <e.g. running the migration on a copy of existing data, and rolling it back>.
```

## Time limit

A target time shortens long runs, but the agent may stop before the work is finished. State what to drop:

```text
Aim for about <60> minutes in total. If time runs short, finish and commit the current slice, don't start the next one, and tell me what is left. Don't skip tests or review to save time.
```

## Unattended run

Add this to either prompt when you won't be there to answer questions:

```text
I won't be available during the run. Make reversible choices yourself and record them in the review document. If a slice is blocked by a decision only I can make, stop there and report; don't start slices that depend on it.
```
