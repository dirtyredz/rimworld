<#
.SYNOPSIS
  Build a release-snapshot commit for a mod's public repo: a child of origin/main whose tree is -Branch minus the private files in $excluded (docket.json, docs/items/, gate marker, agent files).
.DESCRIPTION
  Works on mods/<Mod> (its own git repo). Fetches origin, resolves -Branch, builds the snapshot tree with a temporary index
  (the working tree, the index and -Branch are never touched), and commits it with commit-tree on top of origin/main:
  'Release snapshot of <Branch>@<shortsha>'. Prints the diff stat against origin/main and compares the tree with
  origin/main^{tree} (MATCH/DIFFER; MATCH means the branch adds nothing new to publish). An explicit -Branch other than main is a verification run: DIFFER ends FAILED (exit 1).
  -DryRun creates no commit and no ref (tree objects may be written to the object store; they are unreachable and harmless).
  Without -DryRun it creates only the local ref refs/heads/release/snapshot. It NEVER pushes: publishing is a separate approved step.
  Runs from anywhere. Log: <repo>\.tmp\logs\publish-snapshot-<stamp>.log. Ends OK or FAILED.
.EXAMPLE
  .\publish-snapshot.ps1 -DryRun
  .\publish-snapshot.ps1 -Branch 14f614c -DryRun
#>
param(
  [string]$Mod = 'LayeredLoadouts',
  [string]$Branch = 'main',
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
# From a worktree, mods/ lives in the main checkout (same rule as build.ps1).
$modDir = Join-Path $repo "mods\$Mod"
if (-not (Test-Path $modDir)) {
  $common = (& git -C $repo rev-parse --path-format=absolute --git-common-dir).Trim()
  $modDir = Join-Path (Split-Path $common -Parent) "mods\$Mod"
}
$stamp = '{0:yyyyMMdd-HHmmss}' -f (Get-Date)
$log = Join-Path $repo ".tmp\logs\publish-snapshot-$stamp.log"
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null
function Say($m) { $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m; Write-Host $line; Add-Content $log $line -Encoding ascii }
function Invoke-Git { $out = & git -C $modDir @args 2>&1; if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed: $out" }; ($out | ForEach-Object { "$_" }) }

$snapRef = 'refs/heads/release/snapshot'
# Private/agent files kept out of the public repo (what the initial public release omitted).
$excluded = @('docket.json', 'docs/items', '.structure-review-pending', 'AGENTS.md', 'CLAUDE.md')
$tmpIndex = Join-Path $repo ".tmp\snapshot-index-$stamp"
try {
  if (-not (Test-Path (Join-Path $modDir '.git'))) { throw "Not a git repo: $modDir" }
  Say "mod: $modDir  branch: $Branch  dryrun: $($DryRun.IsPresent)"

  Invoke-Git fetch origin | Out-Null
  $src = (Invoke-Git rev-parse --verify "$Branch^{commit}" | Select-Object -First 1).Trim()
  $short = (Invoke-Git rev-parse --short $src | Select-Object -First 1).Trim()
  $origin = (Invoke-Git rev-parse --verify 'origin/main^{commit}' | Select-Object -First 1).Trim()
  $originTree = (Invoke-Git rev-parse 'origin/main^{tree}' | Select-Object -First 1).Trim()
  Say "source $Branch = $src ($short); origin/main = $origin"

  # Clean state: the checkout of this branch must have no uncommitted changes to tracked files (the snapshot uses committed content only).
  $head = (Invoke-Git rev-parse --abbrev-ref HEAD | Select-Object -First 1).Trim()
  if ($head -eq $Branch) {
    $dirty = @(Invoke-Git status --porcelain --untracked-files=no)
    if ($dirty.Count -gt 0) { Say "warning: $Branch has uncommitted tracked changes (ignored; only committed content is published): $($dirty -join '; ')" }
  }

  $env:GIT_INDEX_FILE = $tmpIndex
  try {
    Invoke-Git read-tree $src | Out-Null
    foreach ($p in $excluded) { & git -C $modDir rm -r --cached --quiet --ignore-unmatch -- $p 2>&1 | Out-Null; if ($LASTEXITCODE -ne 0) { throw "git rm --cached $p failed" } }
    $tree = (Invoke-Git write-tree | Select-Object -First 1).Trim()
  } finally { Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue; Remove-Item $tmpIndex -ErrorAction SilentlyContinue }

  Say "snapshot tree $tree; origin/main tree $originTree -> $(if ($tree -eq $originTree) { 'MATCH' } else { 'DIFFER' })"
  Say "diff stat origin/main..snapshot tree:"
  Invoke-Git diff --stat $origin $tree | ForEach-Object { Say "  $_" }
  if (($PSBoundParameters.ContainsKey('Branch')) -and $Branch -ne 'main' -and $tree -ne $originTree) { throw "verification failed: tree of $Branch differs from origin/main's tree" }

  $msg = "Release snapshot of $Branch@$short"
  if ($DryRun) {
    Say "DRYRUN would commit-tree $tree -p $origin -m '$msg' and set $snapRef (no refs created)"
    Say 'OK (dry run). Publishing is a separate approved step.'
    return
  }

  $commit = (Invoke-Git commit-tree $tree -p $origin -m $msg | Select-Object -First 1).Trim()
  Invoke-Git update-ref $snapRef $commit | Out-Null
  Say "created $snapRef = $commit ($msg)"
  Say 'not pushed. Publishing release/snapshot to origin main is a separate approved step.'
  Say 'OK'
} catch {
  Say "FAILED: $($_.Exception.Message)"
  exit 1
}
