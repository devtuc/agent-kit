#Requires -Version 7
<#
.SYNOPSIS
    Copies the project agent skeleton into a repository, optionally vendoring the personal layer for cloud sessions.

.DESCRIPTION
    Create mode (-Name, -Slug):
        Copies kit/project into -Path, renaming __SLUG__ and replacing __PROJECT__/__SLUG__ placeholders.
        Never overwrites existing files; skipped files are listed.
        Enables core.symlinks for the repository and creates .claude/skills -> ../.agents/skills.
        -InitBeads runs `bd init --skip-agents --init-if-missing`; Beads integrations come from the global layer.
        -Cloud also vendors the personal layer (see -Update).

    Update mode (-Update):
        Vendors the personal layer for cloud sessions, which cannot read ~/.codex, ~/.claude, or ~/.gemini/config:
        kit/home/codex/AGENTS.md -> .agents/personal.md, and the generic agents -> .claude/agents/, .codex/agents/, and .agents/agents/.
        Overwrites only these vendored files and adds a pointer line to AGENTS.md when missing.
        Use it to add cloud support to an existing repository or to refresh it after the kit changes.

    Use -Cloud/-Update only for personal repositories. Company repositories rely on the user-level layer.

.EXAMPLE
    ./New-AgentProject.ps1 -Path V:\Projects\foo -Name 'Foo Service' -Slug foo -InitBeads -Cloud

.EXAMPLE
    ./New-AgentProject.ps1 -Path V:\Projects\foo -Update
#>
[CmdletBinding(DefaultParameterSetName = 'Create')]
param(
    [Parameter(Mandatory)][string]$Path,
    [Parameter(Mandatory, ParameterSetName = 'Create')][string]$Name,
    [Parameter(Mandatory, ParameterSetName = 'Create')][ValidatePattern('^[a-z0-9]+(-[a-z0-9]+)*$')][string]$Slug,
    [Parameter(ParameterSetName = 'Create')][switch]$InitBeads,
    [Parameter(ParameterSetName = 'Create')][switch]$Cloud,
    [Parameter(Mandatory, ParameterSetName = 'Update')][switch]$Update
)

$ErrorActionPreference = 'Stop'
$kit = Join-Path $PSScriptRoot '..' | Resolve-Path
$target = Resolve-Path $Path

function Copy-Vendored([string]$Source, [string]$Relative, [string]$Header) {
    $destination = Join-Path $target $Relative
    New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
    $content = Get-Content $Source -Raw
    if ($Header) {
        $content = "$($Header)`n`n$($content)"
    }
    $existing = if (Test-Path $destination) { Get-Content $destination -Raw } else { $null }
    if ($existing -ceq $content) {
        Write-Host "ok      $($Relative)"
        return
    }
    Set-Content -Path $destination -Value $content -NoNewline -Encoding utf8NoBOM
    Write-Host "$(if ($null -eq $existing) { 'create ' } else { 'update ' }) $($Relative)"
}

function Install-PersonalLayer {
    $kitHome = Join-Path $kit 'home'
    Copy-Vendored (Join-Path $kitHome 'codex\AGENTS.md') '.agents\personal.md' `
        '<!-- Vendored from agent-kit/home/codex/AGENTS.md for cloud sessions. Do not edit here; run New-AgentProject.ps1 -Update. -->'
    Get-ChildItem (Join-Path $kitHome 'claude\agents') -Filter *.md | ForEach-Object {
        Copy-Vendored $_.FullName ".claude\agents\$($_.Name)"
    }
    Get-ChildItem (Join-Path $kitHome 'codex\agents') -Filter *.toml | ForEach-Object {
        Copy-Vendored $_.FullName ".codex\agents\$($_.Name)"
    }
    Get-ChildItem (Join-Path $kitHome 'antigravity\agents') -Filter *.md | ForEach-Object {
        Copy-Vendored $_.FullName ".agents\agents\$($_.Name)"
    }

    $agentsPath = Join-Path $target 'AGENTS.md'
    if (-not (Test-Path $agentsPath)) {
        Write-Warning 'AGENTS.md not found; add a pointer to .agents/personal.md manually.'
        return
    }
    $agents = Get-Content $agentsPath -Raw
    if ($agents -match [regex]::Escape('.agents/personal.md')) {
        Write-Host 'ok      AGENTS.md pointer'
        return
    }
    $pointer = 'If personal workflow rules are not in your context (cloud sessions), read `.agents/personal.md`.'
    $newline = if ($agents -match "`r`n") { "`r`n" } else { "`n" }
    # Line patterns stop before CR so CRLF files match; .NET (?m)$ only matches before LF.
    $anchor = [regex]::new('(?m)^Personal workflow rules[^\r\n]*')
    $heading = [regex]::new('(?m)^# [^\r\n]*')
    $agents = if ($anchor.IsMatch($agents)) {
        $anchor.Replace($agents, { param($m) "$($m.Value) $($pointer)" }, 1)
    }
    elseif ($heading.IsMatch($agents)) {
        $heading.Replace($agents, { param($m) "$($m.Value)$($newline)$($newline)$($pointer)" }, 1)
    }
    else {
        "$($pointer)$($newline)$($newline)$($agents)"
    }
    Set-Content -Path $agentsPath -Value $agents -NoNewline -Encoding utf8NoBOM
    Write-Host 'update  AGENTS.md pointer'
}

if ($PSCmdlet.ParameterSetName -eq 'Update') {
    Install-PersonalLayer
    return
}

$source = Join-Path $kit 'project' | Resolve-Path
Get-ChildItem $source -Recurse -File -Force | ForEach-Object {
    $relative = [IO.Path]::GetRelativePath($source, $_.FullName).Replace('__SLUG__', $Slug)
    $destination = Join-Path $target $relative
    if (Test-Path $destination) {
        Write-Host "skip    $($relative) (exists)"
        return
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
    $content = (Get-Content $_.FullName -Raw).Replace('__PROJECT__', $Name).Replace('__SLUG__', $Slug)
    Set-Content -Path $destination -Value $content -NoNewline -Encoding utf8NoBOM
    Write-Host "create  $($relative)"
}

git -C $target config core.symlinks true
$skillsLink = Join-Path $target '.claude\skills'
if (-not (Test-Path $skillsLink)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $skillsLink) | Out-Null
    New-Item -ItemType SymbolicLink -Path $skillsLink -Target '..\.agents\skills' | Out-Null
    Write-Host 'create  .claude/skills -> ../.agents/skills'
}
else {
    Write-Host 'skip    .claude/skills (exists)'
}

if ($Cloud) {
    Install-PersonalLayer
}

if ($InitBeads) {
    # --skip-agents: Beads skill, hooks, and instructions come from the global layer (Install-AgentHome.ps1).
    # bd -C requires an existing workspace, so init runs from the target directory.
    Push-Location $target
    try {
        bd init --non-interactive --skip-agents --init-if-missing
    }
    finally {
        Pop-Location
    }
}

Write-Host "Fill the <!-- --> placeholders in AGENTS.md, docs/AGENT_WORKFLOW.md, and .agents/skills/$($Slug)-developer/."
