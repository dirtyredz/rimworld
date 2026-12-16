<#
.SYNOPSIS
  Library dot-sourced by desk.ps1: tunnel, token and desk-control JSON-RPC plumbing. Not run directly.
#>
# Expects the caller to define: $repo, $EvidenceDir, $Port, $DryRun, $logFile.

$script:rpcId = 100
$script:token = $null
$sshOpts = @('-o', 'BatchMode=yes', '-o', 'LogLevel=ERROR', '-o', 'ConnectTimeout=15')
$tokenFile = 'G:\desk-control-ci\desk-token.txt'   # on build-host; written by build-host-mcp desk-session.ps1 start
$pidFile = Join-Path $EvidenceDir 'tunnel.pid'

function Say([string]$m) {
  $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m
  Write-Host $line
  if (-not $DryRun) { Add-Content $logFile $line -Encoding ascii }
}

function Test-Tunnel {
  if (-not (Test-Path $pidFile)) { return $false }
  $p = Get-Process -Id ([int](Get-Content $pidFile)) -ErrorAction SilentlyContinue
  return [bool]($p -and $p.ProcessName -eq 'ssh')
}

function Start-Tunnel {
  if ($DryRun) { Say "DRYRUN would: start hidden 'ssh -N -L ${Port}:127.0.0.1:${Port} build-host' (PID to $pidFile) unless already running"; return }
  if (Test-Tunnel) { Say 'tunnel already running'; return }
  $p = Start-Process ssh -ArgumentList (@('-N', '-L', "${Port}:127.0.0.1:${Port}") + $sshOpts + 'build-host') -WindowStyle Hidden -PassThru
  Set-Content $pidFile $p.Id -Encoding ascii
  Start-Sleep -Seconds 2
  if ($p.HasExited) { Remove-Item $pidFile -ErrorAction SilentlyContinue; throw 'ssh tunnel exited immediately (is the desk lease started on build-host?)' }
  Say "tunnel started (PID $($p.Id))"
}

function Stop-Tunnel {
  if ($DryRun) { Say "DRYRUN would: stop the tunnel PID in $pidFile and delete it"; return }
  if (Test-Tunnel) { Stop-Process -Id ([int](Get-Content $pidFile)) -Force; Say 'tunnel stopped' } else { Say 'no tunnel running' }
  Remove-Item $pidFile -ErrorAction SilentlyContinue
}

function Get-Token {
  # Held in memory only: never logged, never written to disk.
  if (-not $script:token) {
    $script:token = ((& ssh @sshOpts build-host "Get-Content $tokenFile") -join '').Trim()
    if ($LASTEXITCODE -ne 0 -or -not $script:token) { throw 'could not read the desk token over ssh (lease not started?)' }
  }
  $script:token
}

function Invoke-Desk([string]$method, $params) {
  $script:rpcId++
  $body = @{ jsonrpc = '2.0'; id = $script:rpcId; method = $method; params = $params } | ConvertTo-Json -Depth 10 -Compress
  Invoke-RestMethod -Uri "http://127.0.0.1:$Port/mcp" -Method Post -Headers @{ Authorization = "Bearer $(Get-Token)" } `
    -ContentType 'application/json' -Body $body -TimeoutSec 60
}

# Each verb runs as its own process, so re-initialize the MCP session first.
function Invoke-DeskTool([string]$name, $toolArgs = @{}) {
  $null = Invoke-Desk 'initialize' @{ protocolVersion = '2024-11-05'; capabilities = @{}; clientInfo = @{ name = 'desk.ps1'; version = '1' } }
  Invoke-Desk 'tools/call' @{ name = $name; arguments = $toolArgs }
}

function Get-ShotPath([string]$name) {
  $leaf = [IO.Path]::GetFileName($name)
  if (-not $leaf -or $leaf -ne $name -or $leaf.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0) { throw "-Name must be a plain file name, got '$name'" }
  $root = [IO.Path]::GetFullPath($EvidenceDir).TrimEnd('\') + '\'
  $path = [IO.Path]::GetFullPath((Join-Path $EvidenceDir "$leaf.png"))
  if (-not $path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { throw "screenshot path escapes the evidence dir: $path" }
  $path
}

function Save-Shot([string]$name) {
  $path = Get-ShotPath $name
  # inline=true is required, otherwise the PNG is not returned in the response.
  $r = Invoke-DeskTool 'screenshot' @{ inline = $true }
  $img = $r.result.content | Where-Object { $_.type -eq 'image' } | Select-Object -First 1
  if (-not $img) { throw "screenshot returned no image: $($r | ConvertTo-Json -Depth 6 -Compress)" }
  [IO.File]::WriteAllBytes($path, [Convert]::FromBase64String($img.data))
  Say "screenshot: $path"
}

function Get-RemotePrefsSize {
  $prefs = '~\AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios\Config\Prefs.xml'
  $xml = (& ssh @sshOpts build-host "Get-Content '$prefs' -Raw") -join "`n"
  if ($LASTEXITCODE -ne 0) { throw "could not read $prefs on build-host" }
  $w = [regex]::Match($xml, '(?i)<ScreenWidth>(\d+)</ScreenWidth>').Groups[1].Value
  $h = [regex]::Match($xml, '(?i)<ScreenHeight>(\d+)</ScreenHeight>').Groups[1].Value
  "${w}x${h}"
}
