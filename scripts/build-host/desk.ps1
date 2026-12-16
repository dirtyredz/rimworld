<#
.SYNOPSIS
  Thin helper for driving the build-host interactive desktop through desk-control (screenshot/click/key/type/wait).
.DESCRIPTION
  The agent drives each test itself; this script encodes no scenarios and no assertions.
  Prerequisite: the desk lease is started on build-host (build-host-mcp scripts/build-host/desk-session.ps1 -Action start).
  Verbs:
    tunnel-start | tunnel-stop   hidden 'ssh -N -L <Port>:127.0.0.1:<Port> build-host', PID tracked in <EvidenceDir>\tunnel.pid
    shot -Name n                 screenshot (inline=true) saved as <EvidenceDir>\n.png
    click -X -Y [-Name n]        click at game-window coordinates, wait for the screen to settle, optional screenshot
    key -Key k [-Name n]         press a key ('/' opens the RimWorld debug menu; send it literally), settle, optional shot
    type -Text t [-Name n]       type text, settle, optional shot
    wait [-Seconds s]            wait_settled (default 3)
    kill-osk                     stop osk/TabTip on build-host (the on-screen keyboard covers the game)
    check-prefs                  print ScreenWidth x ScreenHeight from build-host's RimWorld Prefs.xml (needs 1024x768)
  The tunnel is started on demand by the desk verbs. The desk token is read over ssh into memory per call;
  it is never printed, logged or written to disk. Log: <EvidenceDir>\desk.log. Ends OK or FAILED.
  Game launch and startup dialogs: see docs/GOTCHAS.md (build-host desk testing).
  Assumption: the type tool is named 'type' with a 'text' argument (not yet exercised).
.PARAMETER Verb         see above.
.PARAMETER EvidenceDir  Default <repo>\.tmp\build-host-test (gitignored).
.PARAMETER Port         desk-control loopback port (default 47800).
.PARAMETER DryRun       Print what would be called; no network or ssh calls, no log.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][ValidateSet('tunnel-start', 'tunnel-stop', 'shot', 'click', 'key', 'type', 'wait', 'kill-osk', 'check-prefs')][string]$Verb,
  [string]$Name, [int]$X, [int]$Y, [string]$Key, [string]$Text, [int]$Seconds = 3,
  [string]$EvidenceDir, [ValidateRange(1024, 65535)][int]$Port = 47800, [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not $EvidenceDir) { $EvidenceDir = Join-Path $repo '.tmp\build-host-test' }
$EvidenceDir = [IO.Path]::GetFullPath($(if ([IO.Path]::IsPathRooted($EvidenceDir)) { $EvidenceDir } else { Join-Path $PWD.Path $EvidenceDir }))
$logFile = Join-Path $EvidenceDir 'desk.log'
if (-not $DryRun) { New-Item -ItemType Directory -Force $EvidenceDir | Out-Null }
. (Join-Path $PSScriptRoot 'desk-lib.ps1')

function Complete-Step([string]$tool, $toolArgs) {
  if ($DryRun) {
    Say "DRYRUN would: ensure tunnel; desk tool '$tool' $(($toolArgs | ConvertTo-Json -Compress)); wait_settled $Seconds; $(if ($Name) { "screenshot -> $Name.png" } else { 'no screenshot' })"
    return
  }
  Start-Tunnel
  if ($tool) { $null = Invoke-DeskTool $tool $toolArgs }
  $null = Invoke-DeskTool 'wait_settled' @{ timeout = $Seconds }
  if ($Name) { Save-Shot $Name }
}

try {
  if ($Name) { $null = Get-ShotPath $Name }
  Say "begin $Verb$(if ($DryRun) { ' (dry run)' })"
  switch ($Verb) {
    'tunnel-start' { Start-Tunnel }
    'tunnel-stop' { Stop-Tunnel }
    'shot' {
      if (-not $Name) { throw '-Name is required' }
      if ($DryRun) { Say "DRYRUN would: ensure tunnel; screenshot (inline=true) -> $EvidenceDir\$Name.png" } else { Start-Tunnel; Save-Shot $Name }
    }
    'click' { Complete-Step 'click' @{ x = $X; y = $Y } }
    'key' { if (-not $Key) { throw '-Key is required' }; Complete-Step 'key' @{ key = $Key } }
    'type' { if (-not $Text) { throw '-Text is required' }; Complete-Step 'type' @{ text = $Text } }
    'wait' { Complete-Step $null @{} }
    'kill-osk' {
      if ($DryRun) { Say "DRYRUN would: ssh build-host Stop-Process -Name osk,TabTip -Force" }
      else { & ssh @sshOpts build-host 'Stop-Process -Name osk,TabTip -Force -ErrorAction SilentlyContinue'; Say 'osk/TabTip stop requested' }
    }
    'check-prefs' {
      if ($DryRun) { Say 'DRYRUN would: ssh build-host read RimWorld Prefs.xml, print ScreenWidth x ScreenHeight (needs 1024x768)' }
      else {
        $size = Get-RemotePrefsSize
        Say "build-host Prefs.xml resolution: $size"
        if ($size -ne '1024x768') { throw "resolution is $size, need 1024x768 (set ScreenWidth/ScreenHeight in Prefs.xml while the game is closed)" }
      }
    }
  }
  Say "OK: $Verb"
  exit 0
} catch {
  Say "FAILED: $Verb - $($_.Exception.Message)"
  exit 1
}
