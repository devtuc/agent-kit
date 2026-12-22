#Requires -Version 7
<#
.SYNOPSIS
    Antigravity SessionStart hook that injects `bd prime` output when the workspace uses Beads.
#>
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

function Write-EmptyResult {
    Write-Output '{}'
    exit 0
}

if (-not (Get-Command bd -ErrorAction SilentlyContinue)) {
    Write-EmptyResult
}

$raw = [Console]::In.ReadToEnd()
$payload = $null
if (-not [string]::IsNullOrWhiteSpace($raw)) {
    try {
        $payload = $raw | ConvertFrom-Json
    }
    catch {
        $payload = $null
    }
}

$workDir = $null
if ($payload -and $payload.cwd -and (Test-Path -LiteralPath $payload.cwd -PathType Container)) {
    $workDir = $payload.cwd
}
elseif ($payload -and $payload.workspacePaths -and $payload.workspacePaths.Count -gt 0 -and (Test-Path -LiteralPath $payload.workspacePaths[0] -PathType Container)) {
    $workDir = $payload.workspacePaths[0]
}

if (-not $workDir) {
    Write-EmptyResult
}

Push-Location -LiteralPath $workDir
try {
    $lines = & bd prime 2>$null
    $exitCode = $LASTEXITCODE
}
finally {
    Pop-Location
}

$text = ($lines -join "`n").Trim()
if ($exitCode -ne 0 -or [string]::IsNullOrWhiteSpace($text)) {
    Write-EmptyResult
}

@{
    injectSteps = @(
        @{
            systemMessage = @{
                systemMessage = $text
            }
        }
    )
} | ConvertTo-Json -Depth 5 -Compress
