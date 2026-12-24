<#
.SYNOPSIS
  Check that an OLD LayeredLoadouts save maps to all-Custom pawn loadouts with tags unchanged under the premade format.
.DESCRIPTION
  Game-free. Copies -Save into <repo>\.tmp\save-compat\ (the original is only read, never touched), then runs the
  SkippableFact AnOldSaveCopyLoadsEveryPawnAsCustomWithItsTagsUnchanged in the LayeredLoadouts Tests project with
  LL_SAVE_COPY pointing at the copy. The test reads the save at XML level with the names Scribe writes and runs the rows
  through the production LoadoutChoice and PawnStates.
  Proves: no `premade` node anywhere, so every pawn loads Custom; rows load identically to before; unresolved refs listed.
  Cannot prove: a real Scribe load, reference resolution inside the game, defs removed with mods.
  -DryRun logs the plan without copying the save or running tests. Runs from anywhere.
  Log: <repo>\.tmp\logs\check-save-compat-<stamp>.log.
  Ends OK or FAILED.
.PARAMETER Worktree
  Override the LayeredLoadouts checkout. Defaults to mods\LayeredLoadouts here or in the main checkout.
#>
param(
  [Parameter(Mandatory)][string]$Save,
  [string]$Worktree,
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$stamp = '{0:yyyyMMdd-HHmmss}' -f (Get-Date)
$log = Join-Path $repo ".tmp\logs\check-save-compat-$stamp.log"
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null
function Say($m) { $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m; Write-Host $line; Add-Content $log $line -Encoding ascii }

try {
  if (-not (Test-Path $Save)) { throw "Save not found: $Save" }
  if (-not $Worktree) {
    $Worktree = Join-Path $repo 'mods\LayeredLoadouts'
    if (-not (Test-Path $Worktree)) {
      $common = & git -C $repo rev-parse --path-format=absolute --git-common-dir
      if ($LASTEXITCODE -eq 0 -and $common) {
        $Worktree = Join-Path (Split-Path $common) 'mods\LayeredLoadouts'
      }
    }
  }
  $proj = Join-Path $Worktree 'Tests\LayeredLoadouts.Tests.csproj'
  if (-not (Test-Path $proj)) { throw "Tests project not found: $proj" }
  $dir = Join-Path $repo '.tmp\save-compat'
  $copy = Join-Path $dir ('{0}-{1}.rws' -f [IO.Path]::GetFileNameWithoutExtension($Save), $stamp)
  $reportFile = Join-Path $dir "report-$stamp.txt"

  if ($DryRun) {
    Say "DRYRUN copy '$Save' -> '$copy'"
    Say "DRYRUN dotnet test $proj -c Release --filter FullyQualifiedName~SaveCompatTests (LL_SAVE_COPY=$copy)"
    Say 'OK (dry run, log only)'
    return
  }

  New-Item -ItemType Directory -Force $dir | Out-Null
  $srcHash = (Get-FileHash $Save -Algorithm SHA256).Hash
  # shared read: the game may be running and holding the save
  $in = [IO.File]::Open($Save, 'Open', 'Read', 'ReadWrite, Delete')
  try { $out = [IO.File]::Create($copy); try { $in.CopyTo($out) } finally { $out.Dispose() } } finally { $in.Dispose() }
  Say "copied $Save -> $copy ($((Get-Item $copy).Length) bytes)"

  $env:LL_SAVE_COPY = $copy
  $env:LL_SAVE_REPORT = $reportFile
  $result = & dotnet test $proj -c Release --filter 'FullyQualifiedName~SaveCompatTests' --logger 'console;verbosity=normal' 2>&1
  $code = $LASTEXITCODE
  $result | Select-Object -Last 15 | ForEach-Object { Say "  $_" }
  if (Test-Path $reportFile) { Get-Content $reportFile | ForEach-Object { Say $_ } } else { Say 'no report written (test skipped or crashed)' }

  if ((Get-FileHash $Save -Algorithm SHA256).Hash -ne $srcHash) { Say 'note: the original save changed during the run (the game saved); the copy was checked' }
  if ($code -ne 0 -or -not (Test-Path $reportFile)) { throw "dotnet test exit $code" }
  Say 'OK'
} catch {
  Say "FAILED: $($_.Exception.Message)"
  exit 1
}
