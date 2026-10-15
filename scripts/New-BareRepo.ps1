#Requires -Version 7.3
<#
.SYNOPSIS
    Creates a repository in the bare + sibling-worktree layout.

.DESCRIPTION
    Layout:
        <Path>\.bare        bare repository (shared objects, config, and Beads workspace)
        <Path>\<worktree>   first worktree, checked out on -Branch

    Without -Url: initializes a new repository whose first worktree is an unborn -Branch (default: main).
    With -Url: bare-clones the remote, configures remote-tracking refs (bare clones omit them),
    and checks out -Branch (default: the remote's default branch) with upstream tracking.
    An empty remote falls back to an unborn branch.

    Sets core.symlinks=true for all worktrees. Then run New-AgentProject.ps1 against the worktree.

.EXAMPLE
    ./New-BareRepo.ps1 -Path V:\Projects\foo

.EXAMPLE
    ./New-BareRepo.ps1 -Path V:\Projects\foo -Url https://example.com/org/foo.git -Branch develop
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Url,
    [string]$Branch,
    # Worktree directory name; defaults to the branch name with '/' replaced by '-'.
    [string]$WorktreeName
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

function Test-GitRef([string]$Ref) {
    # Local scope: a missing ref is an expected non-zero exit, not an error.
    $PSNativeCommandUseErrorActionPreference = $false
    git -C $bare show-ref --verify --quiet $Ref
    return $LASTEXITCODE -eq 0
}

if ((Test-Path $Path) -and (Get-ChildItem -LiteralPath $Path -Force | Select-Object -First 1)) {
    throw "Path is not empty: $($Path)"
}
if ($Url -and $Branch) {
    $heads = git ls-remote --heads $Url
    if ($heads -and -not ($heads | Where-Object { $_ -match "\srefs/heads/$([regex]::Escape($Branch))$" })) {
        throw "Branch '$($Branch)' not found on the remote."
    }
}
$root = (New-Item -ItemType Directory -Force -Path $Path).FullName
$bare = Join-Path $root '.bare'

if ($Url) {
    git clone --bare $Url $bare
    git -C $bare config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
    git -C $bare fetch --prune origin
    if (-not $Branch) {
        $Branch = git -C $bare symbolic-ref --short HEAD
    }
}
else {
    if (-not $Branch) {
        $Branch = 'main'
    }
    git init --bare --initial-branch=$Branch $bare
}

git -C $bare config core.symlinks true

if (-not $WorktreeName) {
    $WorktreeName = $Branch.Replace('/', '-')
}
$worktree = Join-Path $root $WorktreeName

if (Test-GitRef "refs/heads/$($Branch)") {
    git -C $bare worktree add $worktree $Branch
    if ($Url) {
        git -C $worktree branch --set-upstream-to="origin/$($Branch)"
    }
}
else {
    if ($Url) {
        if (git -C $bare for-each-ref --count=1 refs/heads) {
            throw "Branch '$($Branch)' not found on the remote."
        }
        Write-Warning 'Remote is empty; creating an unborn branch.'
    }
    git -C $bare worktree add --orphan -b $Branch $worktree
}

Write-Host "Repository: $($bare)"
Write-Host "Worktree:   $($worktree) [$($Branch)]"
Write-Host "Next:       New-AgentProject.ps1 -Path '$($worktree)' -Name <name> -Slug <slug> -InitBeads"
Write-Host "Add slices: git -C '$($bare)' worktree add ..\<name> -b <branch> $($Branch)"
