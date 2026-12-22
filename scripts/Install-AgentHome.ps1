#Requires -Version 7
<#
.SYNOPSIS
    Installs the user-level agent layer (Codex + Claude Code + Antigravity) from this kit.

.DESCRIPTION
    - Runs `bd setup codex --global` and `bd setup claude --global` (Beads skill, hooks, Codex AGENTS block).
    - Symlinks the kit's global instructions and agent definitions into ~/.codex, ~/.claude, and ~/.gemini/config.
      Existing regular files are renamed to *.bak-<timestamp> first.
    - Sets Claude Code keys `autoMemoryEnabled` and `autoCompactWindow` in ~/.claude/settings.json.
    - Sets `model_auto_compact_token_limit` in ~/.codex/config.toml when absent.
    - Registers the Antigravity `beads-prime` SessionStart hook in ~/.gemini/config/hooks.json (unless -SkipBeads).

    Symlinks require Windows Developer Mode (or an elevated shell).
    Re-run after `bd setup ... --global` if it replaced ~/.codex/AGENTS.md with a regular file.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [int]$AutoCompactWindow = 400000,
    [switch]$SkipBeads
)

$ErrorActionPreference = 'Stop'
$kitHome = Join-Path $PSScriptRoot '..\home' | Resolve-Path
$codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
$claudeHome = Join-Path $HOME '.claude'
$antigravityHome = Join-Path $HOME '.gemini\config'
$stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Set-Link([string]$Link, [string]$Target) {
    $item = Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -eq 'SymbolicLink' -and $item.Target -eq $Target) {
        Write-Host "ok      $($Link)"
        return
    }
    if ($item) {
        if ($item.LinkType) {
            Remove-Item -LiteralPath $Link -Force
        }
        else {
            Rename-Item -LiteralPath $Link -NewName "$($item.Name).bak-$($stamp)"
            Write-Host "backup  $($Link).bak-$($stamp)"
        }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $Link) | Out-Null
    New-Item -ItemType SymbolicLink -Path $Link -Target $Target | Out-Null
    Write-Host "linked  $($Link) -> $($Target)"
}

if (-not $SkipBeads) {
    if (-not (Get-Command bd -ErrorAction SilentlyContinue)) {
        throw 'bd not found on PATH; install Beads or pass -SkipBeads.'
    }
    bd setup codex --global
    bd setup claude --global
}

Set-Link (Join-Path $codexHome 'AGENTS.md') (Join-Path $kitHome 'codex\AGENTS.md')
Set-Link (Join-Path $claudeHome 'CLAUDE.md') (Join-Path $kitHome 'claude\CLAUDE.md')
Set-Link (Join-Path $antigravityHome 'AGENTS.md') (Join-Path $kitHome 'codex\AGENTS.md')
Set-Link (Join-Path $antigravityHome 'rules\antigravity.md') (Join-Path $kitHome 'antigravity\rules\antigravity.md')

Get-ChildItem (Join-Path $kitHome 'claude\agents') -Filter *.md | ForEach-Object {
    Set-Link (Join-Path $claudeHome "agents\$($_.Name)") $_.FullName
}
Get-ChildItem (Join-Path $kitHome 'codex\agents') -Filter *.toml | ForEach-Object {
    Set-Link (Join-Path $codexHome "agents\$($_.Name)") $_.FullName
}
Get-ChildItem (Join-Path $kitHome 'antigravity\agents') -Filter *.md | ForEach-Object {
    Set-Link (Join-Path $antigravityHome "agents\$($_.Name)") $_.FullName
}

# Claude Code settings
$settingsPath = Join-Path $claudeHome 'settings.json'
$settings = if (Test-Path $settingsPath) { Get-Content $settingsPath -Raw | ConvertFrom-Json -AsHashtable } else { @{} }
$settings['autoMemoryEnabled'] = $false
$settings['autoCompactWindow'] = $AutoCompactWindow
$settings | ConvertTo-Json -Depth 20 | Set-Content -Path $settingsPath -Encoding utf8NoBOM
Write-Host "set     $($settingsPath): autoMemoryEnabled=false, autoCompactWindow=$($AutoCompactWindow)"

# Codex config: top-level key must precede the first [table]
$configPath = Join-Path $codexHome 'config.toml'
$config = if (Test-Path $configPath) { Get-Content $configPath -Raw } else { '' }
if ($config -notmatch '(?m)^model_auto_compact_token_limit\s*=') {
    $line = "model_auto_compact_token_limit = $($AutoCompactWindow)"
    $config = if ($config -match '(?m)^\[') { [regex]::new('(?m)^(?=\[)').Replace($config, "$($line)`n", 1) } else { "$($line)`n$($config)" }
    Set-Content -Path $configPath -Value $config -NoNewline -Encoding utf8NoBOM
    Write-Host "set     $($configPath): $($line)"
}
else {
    Write-Host "ok      $($configPath): model_auto_compact_token_limit already set"
}

# Antigravity Beads SessionStart hook
if (-not $SkipBeads) {
    Set-Link (Join-Path $antigravityHome 'hooks\beads-session-start.ps1') (Join-Path $kitHome 'antigravity\hooks\beads-session-start.ps1')
    $hooksPath = Join-Path $antigravityHome 'hooks.json'
    $hooks = if (Test-Path $hooksPath) { Get-Content $hooksPath -Raw | ConvertFrom-Json -AsHashtable } else { @{} }
    $hooks['beads-prime'] = @{
        SessionStart = @(
            @{
                type    = 'command'
                command = 'pwsh -NoProfile -NonInteractive -File ./hooks/beads-session-start.ps1'
                timeout = 15
            }
        )
    }
    New-Item -ItemType Directory -Force -Path $antigravityHome | Out-Null
    $hooks | ConvertTo-Json -Depth 20 | Set-Content -Path $hooksPath -Encoding utf8NoBOM
    Write-Host "set     $($hooksPath): beads-prime SessionStart hook"
}
