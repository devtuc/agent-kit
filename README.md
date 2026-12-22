# agent-kit

Shared Codex, Claude Code, and Antigravity setup: one set of instructions, agents, and skills for all three tools, with Beads for durable task state.

## Layers

| Layer | Location | Content |
| --- | --- | --- |
| Personal (all projects) | `home/` → symlinked into `~/.codex`, `~/.claude`, and `~/.gemini/config` | Communication style, implementation and git rules, Beads task lifecycle, delegation policy, generic agents (`researcher`, `implementer`, `doc-writer`, `tester`, `reviewer`) |
| Project base | `project/` → copied into each repository | `AGENTS.md` (orientation, boundaries, skills table), `CLAUDE.md` (`@AGENTS.md`), `docs/AGENT_WORKFLOW.md` (context map, verification, safety), `<slug>-developer` skill (review checklist, user-facing documentation writing rules) |
| Add-ons | per repository, as needed | Framework skills (e.g. `aspnet-core`), UI skill, task skills (Jira drafting, patch ports) |

Single sources of truth:

- `home/codex/AGENTS.md` is read by Codex directly, imported by `home/claude/CLAUDE.md` (`@~/.codex/AGENTS.md`), and symlinked to `~/.gemini/config/AGENTS.md` for Antigravity. Tool-only notes stay in `home/claude/CLAUDE.md` and `home/antigravity/rules/antigravity.md`.
- Skills live in `.agents/skills/` (Codex and Antigravity discovery path). `.claude/skills` is a git symlink to it. Requires `core.symlinks=true` and Windows Developer Mode.
- Agent definitions exist per tool (`home/claude/agents/*.md`, `home/codex/agents/*.toml`, `home/antigravity/agents/*.md`) because the formats differ. The instruction bodies are identical; keep them in sync when editing. Metadata (model, effort, tool/sandbox limits) is per tool.

## Setup

`home/` contains the author's personal preferences (communication style, Windows/PowerShell environment, git signing and attribution rules, Beads workflow). Edit `home/codex/AGENTS.md`, `home/claude/CLAUDE.md`, `home/antigravity/rules/antigravity.md`, and the agent models in `home/*/agents/` before running `Install-AgentHome.ps1`; they become your global instructions.

```powershell
# Once per machine; idempotent, safe to re-run
./scripts/Install-AgentHome.ps1

# Per repository: bare + sibling-worktree layout (new repo, or clone with -Url [-Branch])
./scripts/New-BareRepo.ps1 -Path V:\Projects\foo
./scripts/New-BareRepo.ps1 -Path V:\Projects\foo -Url <remote-url>

# Agent skeleton in the first worktree; Beads workspace lands in .bare\.beads, shared by all worktrees
./scripts/New-AgentProject.ps1 -Path V:\Projects\foo\main -Name 'Foo Service' -Slug foo -InitBeads

# Further slices
git -C V:\Projects\foo\.bare worktree add ..\<name> -b <branch> main
```

`-InitBeads` runs `bd init --skip-agents`: the Beads skill, hooks, and instructions come from the global layer, so no per-project Beads files are generated.

Then fill the `<!-- -->` placeholders. Keep `AGENTS.md` short; put routing and verification detail in `docs/AGENT_WORKFLOW.md`. If the repository ships no user-facing documentation, delete `references/guide-writing.md` and its pointers.

## Writing rules for existing repositories

`doc-writer` follows the repository's writing rules for audience, terminology, and documentation-build syntax; without them it falls back to generic style. New projects get the template at `project/.agents/skills/__SLUG__-developer/references/guide-writing.md`. `New-AgentProject.ps1` does not edit existing files, so for an existing repository have an agent in that repository adopt the template:

```text
Adopt the agent-kit writing rules: follow "Adoption steps" under "Writing rules for existing repositories" in <agent-kit>\README.md.
```

### Adoption steps

1. Determine whether the repository ships user-facing documentation: Help guides, end-user or integrator READMEs, or API/CLI reference prose (OpenAPI descriptions, generated docs). If it does not, report that and stop.
2. Choose the skill that owns the documented surface: the UI skill if one exists, otherwise the `<slug>-developer` skill. If its `references/` already contains writing rules, stop and report their location.
3. Copy `<agent-kit>/project/.agents/skills/__SLUG__-developer/references/guide-writing.md` into that skill's `references/`, replacing `__PROJECT__` with the project name.
4. Draft the placeholder sections from the repository: audience and terminology from existing docs and UI labels, link syntax and build commands from the documentation build, examples from existing pages. Delete sections that do not apply. Mark anything inferred rather than found in the repository as an open question.
5. Add the pointers:
   - In the skill's `SKILL.md`: "Before writing or reviewing Help guides, end-user or integrator READMEs, or API reference prose, read [the writing rules](references/guide-writing.md)."
   - In the delegation section of `docs/AGENT_WORKFLOW.md`, or `AGENTS.md` when there is no workflow document: "Delegate <documentation sets> to `doc-writer` with the `<skill>` skill and its [writing rules](<path>)."
   - In the skill's review checklist, if it has one: a row for documented tasks changed without a docs update.
6. Do not commit. Report the files changed, the drafted sections, and the open questions for review.

## Slice delivery rules for existing repositories

The prompts in [prompts/implement-slices.md](prompts/implement-slices.md) rely on the "Slice delivery" section of the developer skill. New projects get it from the template. For an existing repository, have an agent in that repository add it:

```text
Copy the "Slice delivery" section from <agent-kit>\project\.agents\skills\__SLUG__-developer\SKILL.md into this project's developer skill, before its project rules. If the skill already defines a commit format or review document, show me the conflict instead of overwriting it. Don't commit.
```

## Cloud sessions

Claude Code on the web and Codex cloud do not see `~/`. For personal repositories used in the cloud, vendor the personal layer into the repository:

```powershell
# New repository
./scripts/New-AgentProject.ps1 -Path V:\Projects\foo -Name 'Foo Service' -Slug foo -Cloud
# Existing repository, or refresh after editing home/
./scripts/New-AgentProject.ps1 -Path V:\Projects\foo -Update
```

This writes `.agents/personal.md` (copy of `home/codex/AGENTS.md`), `.claude/personal.md` (copy of `home/claude/CLAUDE.md` without its import), `.claude/agents/*.md`, `.codex/agents/*.toml`, and `.agents/agents/*.md`, and adds pointer lines to `AGENTS.md` and `CLAUDE.md`. Local sessions already have the rules and ignore the pointers; the vendored agents override the global ones with identical content. Re-run `-Update` after changing `home/`; vendored copies do not update themselves.

Do not vendor into company repositories. Cloud sessions run without Beads; the task lifecycle applies only when `bd where` finds a workspace.

## Skill guidelines

- Start with one `<slug>-developer` skill covering planning, implementation, and the review checklist. Add a skill only for work with a distinct trigger and enough specific knowledge to justify it (UI design language, Jira drafting, legacy ports).
- Framework skills are add-ons the developer skill references ("load `aspnet-core`, then apply these project constraints"); do not copy framework guidance into project skills.
- Keep skills tool-agnostic: no tool names (`apply_patch`, TodoWrite, Task), no harness-specific syntax. Codex and Antigravity ignore Claude-only frontmatter (`context`, `model`, `hooks`), and Claude and Antigravity ignore `agents/openai.yaml`; split a skill per tool only when it depends on such features.
- Agents do not preload skills. They load the skill named in the delegation or the one whose description matches.

## Prompt templates

Copy-and-paste prompts live in `prompts/`; they are not installed anywhere.

- [Implement slices from a plan](prompts/implement-slices.md)

## Defaults set by Install-AgentHome

- Claude Code: `autoMemoryEnabled: false` (Beads `bd remember` replaces it), `autoCompactWindow: 400000`.
- Codex: `model_auto_compact_token_limit = 400000` (only affects models with a larger window).
- Antigravity: `beads-prime` `SessionStart` hook in `~/.gemini/config/hooks.json` running `bd prime` in the active workspace.
- Beads: global Codex skill (`~/.agents/skills/beads`, also discovered by Antigravity), Codex native hooks, Claude SessionStart `bd prime` hook.

## License

MIT. See [LICENSE](LICENSE).
