# User-facing documentation writing rules

<!-- Keep this file only if __PROJECT__ ships user-facing documentation: Help guides, end-user or integrator READMEs, or API/CLI reference prose. Otherwise delete it and its pointers in SKILL.md, docs/AGENT_WORKFLOW.md, and references/review-checklist.md. Fill every placeholder; delete placeholder sections that do not apply. -->

Apply these rules to <!-- documentation sets and locations, e.g. Help guides in docs/help/, client tool READMEs, operation and field descriptions in the OpenAPI schema -->.

## Audience and product context

<!-- Who reads the docs: role, assumed knowledge, and what they do not know. One sentence on what the product does for them and how to describe it. Preferred terms for the product, its integrations, and sign-in; terms to avoid. -->

## Voice, terminology, and accuracy

* Use direct, professional language, active verbs, and "you" for user actions. Prefer concise, connected sentences over repeated elementary explanations, forced short sentences, or introductions such as "This guide shows you how".
* Keep established technical terms when they are precise. Briefly explain an unfamiliar term when it first affects a task or decision, then use it consistently. Link to shared setup guidance instead of repeating definitions on each page.
* Match UI labels, command names, field names, and status values exactly. Use one name per concept; do not swap in imprecise synonyms to sound simpler.
* Verify behavior against the current implementation and authoritative contract. Do not imply that an intermediate result, such as a queued job, a local record, or a successful check, proves the final outcome.
* Describe available tasks positively. Omit lists of absent features and future promises. Keep a limitation when it changes the reader's action, access, or expected result. Keep concrete consequences beside the relevant step; avoid generic cautionary boilerplate.

## Structure and detail

* Open with the task or purpose in one or two sentences. Put prerequisites and behavior details in the relevant section, not in an introductory catalogue.
* Organize procedural sections around one outcome, with numbered steps for actions that must be performed in order. Use short paragraphs, lists, or tables for concepts and choices; do not turn alternatives into successive steps.
* State what to do, where to do it, and how to recognize the result when it is not self-evident. Explain placeholders and prerequisites needed to run an example.
* Include commands, user-accessible paths, configuration keys, and examples when they are necessary to complete the task. Omit repository paths, code internals, deployment settings, roadmap or slice references, and test details that serve maintainers rather than users.
* Link to the reference for the full contract instead of duplicating an endpoint or option catalogue. Use descriptive link text.

<!-- Link and markup syntax specific to the documentation build (special link schemes, admonitions, generated sections), and the commands that build and check the docs. -->

## Reference descriptions

<!-- Delete this section if the project has no API or CLI reference. -->

* Keep page and group subtitles to one or two sentences about purpose and scope. Do not append field inventories, pagination instructions, migration history, or compatibility policy.
* Keep operation summaries brief and action-oriented. Put exact technical detail in operation, parameter, and field descriptions, or in a labelled shared section for rules that span operations.
* When shortening a description, preserve every supported contract detail (identity, pagination, authorization, compatibility). Relocate details within the reference; do not delete them.

## Examples

Examples establish tone and information placement, not a script to copy into every page.

| Context | Preferred wording or treatment |
| --- | --- |
| <!-- e.g. Getting started introduction --> | <!-- preferred sentence, or what to omit --> |

## Second-pass acceptance

Before accepting a documentation change:

1. Read the page in its task context, including linked setup guidance; verify behavior claims rather than only rewording.
2. Remove generic framing, redundant definitions, repeated introductions, and irrelevant limitations.
3. Preserve the steps, prerequisites, permission distinctions, and operational consequences needed to complete each task.
4. Verify links, exact UI labels, commands, and status values. Read the result as the target reader.

## Keeping docs current

A change that alters a documented task (a page, button, field, command, option, or step) updates the affected documentation in the same slice.
