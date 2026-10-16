# agent-kit

Shared Codex and Claude Code setup: one set of instructions, agents, and skills for both tools, with Beads for durable task state.

## Layers

| Layer | Location | Content |
| --- | --- | --- |
| Personal (all projects) | `home/` → symlinked into `~/.codex` and `~/.claude` | Communication style, implementation and git rules, Beads task lifecycle, delegation policy, generic agents (`researcher`, `implementer`, `doc-writer`, `tester`, `reviewer`) |
| Project base | `project/` → copied into each repository | `AGENTS.md` (orientation, boundaries, skills table), `CLAUDE.md` (`@AGENTS.md`), `docs/AGENT_WORKFLOW.md` (context map, verification, safety), `<slug>-developer` skill |
| Add-ons | per repository, as needed | Framework skills (e.g. `aspnet-core`), UI skill, task skills (Jira drafting, patch ports) |

Single sources of truth:

- `home/codex/AGENTS.md` is read by Codex directly and imported by `home/claude/CLAUDE.md` (`@~/.codex/AGENTS.md`). Claude-only notes stay in `home/claude/CLAUDE.md`.
- Skills live in `.agents/skills/` (Codex discovery path). `.claude/skills` is a git symlink to it. Requires `core.symlinks=true` and Windows Developer Mode.
- Agent definitions exist twice (`home/claude/agents/*.md`, `home/codex/agents/*.toml`) because the formats differ. The instruction bodies are identical; keep them in sync when editing. Metadata (model, effort, tool/sandbox limits) is per tool.

## Setup

`home/` contains the author's personal preferences (communication style, Windows/PowerShell environment, git signing and attribution rules, Beads workflow). Edit `home/codex/AGENTS.md`, `home/claude/CLAUDE.md`, and the agent models in `home/*/agents/` before running `Install-AgentHome.ps1`; they become your global instructions.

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

Then fill the `<!-- -->` placeholders. Keep `AGENTS.md` short; put routing and verification detail in `docs/AGENT_WORKFLOW.md`.

## Cloud sessions

Claude Code on the web and Codex cloud do not see `~/`. For personal repositories used in the cloud, vendor the personal layer into the repository:

```powershell
# New repository
./scripts/New-AgentProject.ps1 -Path V:\Projects\foo -Name 'Foo Service' -Slug foo -Cloud
# Existing repository, or refresh after editing home/
./scripts/New-AgentProject.ps1 -Path V:\Projects\foo -Update
```

This writes `.agents/personal.md` (copy of `home/codex/AGENTS.md`), `.claude/agents/*.md`, and `.codex/agents/*.toml`, and adds a pointer line to `AGENTS.md`. Local sessions already have the rules and ignore the pointer; the vendored agents override the global ones with identical content. Re-run `-Update` after changing `home/`; vendored copies do not update themselves.

Do not vendor into company repositories. Cloud sessions run without Beads; the task lifecycle applies only when `bd where` finds a workspace.

## Skill guidelines

- Start with one `<slug>-developer` skill covering planning, implementation, and the review checklist. Add a skill only for work with a distinct trigger and enough specific knowledge to justify it (UI design language, Jira drafting, legacy ports).
- Framework skills are add-ons the developer skill references ("load `aspnet-core`, then apply these project constraints"); do not copy framework guidance into project skills.
- Keep skills tool-agnostic: no tool names (`apply_patch`, TodoWrite, Task), no harness-specific syntax. Codex ignores Claude-only frontmatter (`context`, `model`, `hooks`) and Claude ignores `agents/openai.yaml`; split a skill per tool only when it depends on such features.
- Agents do not preload skills. They load the skill named in the delegation or the one whose description matches.

## Defaults set by Install-AgentHome

- Claude Code: `autoMemoryEnabled: false` (Beads `bd remember` replaces it), `autoCompactWindow: 400000`.
- Codex: `model_auto_compact_token_limit = 400000` (only affects models with a larger window).
- Beads: global Codex skill (`~/.agents/skills/beads`), Codex native hooks, Claude SessionStart `bd prime` hook.

## License

MIT. See [LICENSE](LICENSE).
