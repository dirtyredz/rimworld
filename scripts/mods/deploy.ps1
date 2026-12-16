<#
.SYNOPSIS
  Install a staged owner mod (default LayeredLoadouts) into RimWorld\Mods, optionally activate it in ModsConfig.xml,
  or undo the last deployment.
.DESCRIPTION
  Deploy (default):
  1. Refuses while any RimWorld* process runs when it targets the live ModsConfig.xml or the live Mods folder
     (-DryRun only warns: it writes nothing).
  2. Refuses when the destination holds a different mod (About.xml packageId differs from the staged one).
  3. Backs up ModsConfig.xml and any prior installed copy to <repo>\.tmp\backups\<stamp>\ and verifies the backup
     (config hash, file count and bytes) before any write. Records deploy.json there for -Undo.
  4. Copies the staged package (build.ps1 output, <repo>\.tmp\dist\<Mod>) to <ModsDir>\<Mod> and verifies the DLL hash.
  5. With -Activate: replaces Compositable Loadouts' active entry (Wiri.compositableloadouts, case-insensitive) in place
     with the staged packageId, or appends it after its dependencies when CL is absent. Rejects duplicate entries or
     CL + fork together. Writes a temp file, validates it, then atomically replaces ModsConfig.xml.
  On a failure after writes, restores from the backup.
  -Undo: restores ModsConfig.xml and the prior installed copy from the latest (or -BackupDir) backup; refuses if
  ModsConfig.xml changed since that deployment.
  Never touches Steam, Workshop content, subscriptions or saves. Runs from anywhere.
  Log: <repo>\.tmp\logs\deploy-<stamp>.log. Ends OK or FAILED.
.PARAMETER Mod         Mod name (folder under dist and Mods). Default LayeredLoadouts.
.PARAMETER Activate    Also activate the mod in ModsConfig.xml (replacing CL in place).
.PARAMETER Undo        Restore the last deployment's backup.
.PARAMETER DryRun      Report what would change; zero writes (no log either).
.PARAMETER DistDir     Staged package. Default <repo>\.tmp\dist\<Mod>.
.PARAMETER ModsDir     Game Mods folder. Default the Steam RimWorld\Mods folder.
.PARAMETER ConfigPath  ModsConfig.xml. Default the live one under LocalLow.
.PARAMETER BackupRoot  Where backups go. Default <repo>\.tmp\backups.
.PARAMETER BackupDir   -Undo only: the backup to restore. Default the newest deploy backup under BackupRoot.
#>
param(
  [string]$Mod = 'LayeredLoadouts',
  [switch]$Activate, [switch]$Undo, [switch]$DryRun,
  [string]$DistDir, [string]$ModsDir, [string]$ConfigPath, [string]$BackupRoot, [string]$BackupDir
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$stamp = '{0:yyyyMMdd-HHmmss}' -f (Get-Date)
$log = Join-Path $repo ".tmp\logs\deploy-$stamp.log"
function Say($m) {
  $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m
  Write-Host $line
  if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null; Add-Content $log $line -Encoding ascii }
}

$liveConfig = Join-Path $env:USERPROFILE 'AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios\Config\ModsConfig.xml'
$liveMods = 'C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods'
$clId = 'Wiri.compositableloadouts'
if (-not $DistDir) { $DistDir = Join-Path $repo ".tmp\dist\$Mod" }
if (-not $ModsDir) { $ModsDir = $liveMods }
if (-not $ConfigPath) { $ConfigPath = $liveConfig }
if (-not $BackupRoot) { $BackupRoot = Join-Path $repo '.tmp\backups' }
$dest = Join-Path $ModsDir $Mod

function Get-PackageId($dir) {
  $about = Join-Path $dir 'About\About.xml'
  if (-not (Test-Path $about)) { return $null }
  ([xml](Get-Content $about -Raw -Encoding UTF8)).ModMetaData.packageId
}
function Get-Tree($dir) {
  $f = @(Get-ChildItem $dir -Recurse -File)
  [pscustomobject]@{ Count = $f.Count; Bytes = [long](($f | Measure-Object Length -Sum).Sum) }
}
function Get-Sha($path) { (Get-FileHash $path -Algorithm SHA256).Hash }
function Load-Config($path) {
  $x = New-Object System.Xml.XmlDocument
  $x.PreserveWhitespace = $true
  $x.Load($path)
  $x
}
function Get-ActiveIds($xml) { @($xml.SelectNodes('//activeMods/li') | ForEach-Object { $_.InnerText }) }
function Count-Id($ids, $id) { @($ids | Where-Object { $_ -ieq $id }).Count }

function Assert-GameClosed {
  $live = ($ConfigPath -ieq $liveConfig) -or ((Join-Path $ModsDir '.') -ieq (Join-Path $liveMods '.'))
  if (-not $live) { Say 'Isolated targets (not the live config or Mods folder): game process check skipped'; return }
  if (Get-Process RimWorld* -ErrorAction SilentlyContinue) {
    if ($DryRun) { Say 'WARNING: a RimWorld process is running; a real run would refuse until the game is closed.'; return }
    throw 'A RimWorld process is running; close the game first (not killing it).'
  }
}

# Atomic config write: temp file next to the target, validated, then File.Replace.
function Write-ConfigAtomic($xml, $forkId) {
  $tmp = "$ConfigPath.deploy-tmp"
  $xml.Save($tmp)
  $ids = Get-ActiveIds (Load-Config $tmp)
  if ((Count-Id $ids $forkId) -ne 1 -or (Count-Id $ids $clId) -ne 0) { Remove-Item $tmp -Force; throw 'Validation of the new ModsConfig.xml failed; live file untouched.' }
  [IO.File]::Replace($tmp, $ConfigPath, [NullString]::Value)
}

function Restore-Backup($bdir) {
  $rec = Get-Content (Join-Path $bdir 'deploy.json') -Raw | ConvertFrom-Json
  $cfgBak = Join-Path $bdir 'ModsConfig.xml'
  if ((Get-Sha $cfgBak) -ne $rec.ConfigSha) { throw "Backup ModsConfig.xml in $bdir does not match its recorded hash" }
  $tmp = "$($rec.ConfigPath).deploy-tmp"
  Copy-Item $cfgBak $tmp -Force
  [IO.File]::Replace($tmp, $rec.ConfigPath, [NullString]::Value)
  Say "Restored $($rec.ConfigPath)"
  if (Test-Path $rec.Dest) { Remove-Item $rec.Dest -Recurse -Force }
  if ($rec.HadPrior) {
    Copy-Item (Join-Path $bdir 'prior') $rec.Dest -Recurse
    $t = Get-Tree $rec.Dest
    if ($t.Count -ne $rec.PriorCount -or $t.Bytes -ne $rec.PriorBytes) { throw "Restored install $($rec.Dest) does not match the backup" }
    Say "Restored prior install $($rec.Dest)"
  } else { Say "Removed $($rec.Dest) (no prior install)" }
}

$wroteBackup = $null
try {
  Say "deploy.ps1 start (Mod=$Mod, Activate=$([bool]$Activate), Undo=$([bool]$Undo), DryRun=$([bool]$DryRun))$(if (-not $DryRun) { "; log $log" })"
  Say "Config $ConfigPath; Mods $ModsDir"
  Assert-GameClosed

  if ($Undo) {
    if (-not $BackupDir) {
      $BackupDir = Get-ChildItem $BackupRoot -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'deploy.json') } |
        Sort-Object Name | Select-Object -Last 1 -ExpandProperty FullName
    }
    if (-not $BackupDir) { throw "No deploy backup found under $BackupRoot" }
    $rec = Get-Content (Join-Path $BackupDir 'deploy.json') -Raw | ConvertFrom-Json
    if ($rec.ConfigPath -ine $ConfigPath) { throw "Backup $BackupDir is for $($rec.ConfigPath), not $ConfigPath" }
    if ((Get-Sha $ConfigPath) -ne $rec.ConfigShaAfter) { throw 'ModsConfig.xml changed since that deployment; refusing to overwrite it. Restore by hand from the backup if intended.' }
    if ($DryRun) { Say "DRY: would restore ModsConfig.xml and $($rec.Dest) from $BackupDir"; Say 'OK'; exit 0 }
    Restore-Backup $BackupDir
    Say 'OK'
    exit 0
  }

  $forkId = Get-PackageId $DistDir
  if (-not $forkId) { throw "No staged package at $DistDir; run build.ps1 first." }
  $dll = Join-Path $DistDir "1.7\Assemblies\$Mod.dll"
  if (-not (Test-Path $dll)) { throw "Staged package has no $dll" }
  $dllSha = Get-Sha $dll
  Say "Staged $forkId from $DistDir (dll sha256 $dllSha)"
  if (-not (Test-Path $ConfigPath)) { throw "Missing $ConfigPath" }
  if (-not (Test-Path $ModsDir)) { throw "Missing Mods folder $ModsDir" }

  $hadPrior = Test-Path $dest
  if ($hadPrior) {
    $priorId = Get-PackageId $dest
    if ($priorId -ine $forkId) { throw "Destination $dest holds '$priorId', not $forkId; refusing to overwrite unknown contents." }
    Say "Prior install at $dest will be replaced"
  }

  # Plan the config change before any write.
  $xml = Load-Config $ConfigPath
  $list = $xml.SelectSingleNode('//activeMods')
  if (-not $list) { throw "No activeMods in $ConfigPath" }
  $ids = Get-ActiveIds $xml
  $configChange = $null
  if ($Activate) {
    $nFork = Count-Id $ids $forkId; $nCl = Count-Id $ids $clId
    if ($nFork -gt 1 -or $nCl -gt 1) { throw "Duplicate entries in activeMods ($forkId x$nFork, $clId x$nCl); fix ModsConfig.xml first." }
    if ($nFork -eq 1 -and $nCl -eq 1) { throw "Both $clId and $forkId are active; fix ModsConfig.xml first." }
    if ($nFork -eq 1) { Say "$forkId already active; config unchanged" }
    elseif ($nCl -eq 1) {
      $node = @($list.SelectNodes('li') | Where-Object { $_.InnerText -ieq $clId })[0]
      $configChange = "replace '$($node.InnerText)' with $forkId in place (position $([array]::IndexOf($ids, $node.InnerText) + 1) of $($ids.Count))"
      $node.InnerText = $forkId
    } else {
      $deps = @(([xml](Get-Content (Join-Path $DistDir 'About\About.xml') -Raw -Encoding UTF8)).ModMetaData.modDependencies.li | ForEach-Object { $_.packageId } | Where-Object { $_ })
      foreach ($d in $deps) { if ((Count-Id $ids $d) -eq 0) { throw "Dependency $d is not active; activate it first." } }
      $items = @($list.SelectNodes('li'))
      $last = $items[$items.Count - 1]
      $li = $xml.CreateElement('li'); $li.InnerText = $forkId
      $ws = $last.PreviousSibling
      $list.InsertAfter($li, $last) | Out-Null
      if ($ws -and $ws.NodeType -eq 'Whitespace') { $list.InsertAfter($xml.CreateWhitespace($ws.Value), $last) | Out-Null }
      $configChange = "append $forkId at the end of activeMods (after its dependencies $($deps -join ', '))"
    }
  }

  $bdir = Join-Path $BackupRoot $stamp
  if ($DryRun) {
    Say "DRY: would back up $ConfigPath$(if ($hadPrior) { " and $dest" }) to $bdir"
    Say "DRY: would copy $DistDir to $dest"
    if ($configChange) { Say "DRY: would $configChange" }
    Say 'OK'
    exit 0
  }

  # Backup and verify before any write.
  New-Item -ItemType Directory -Force $bdir | Out-Null
  Copy-Item $ConfigPath (Join-Path $bdir 'ModsConfig.xml')
  $cfgSha = Get-Sha $ConfigPath
  if ((Get-Sha (Join-Path $bdir 'ModsConfig.xml')) -ne $cfgSha) { throw 'ModsConfig.xml backup hash mismatch' }
  $rec = [ordered]@{ ConfigPath = $ConfigPath; ConfigSha = $cfgSha; ConfigShaAfter = $cfgSha; Dest = $dest; HadPrior = $hadPrior; PriorCount = 0; PriorBytes = 0 }
  if ($hadPrior) {
    Copy-Item $dest (Join-Path $bdir 'prior') -Recurse
    $a = Get-Tree $dest; $b = Get-Tree (Join-Path $bdir 'prior')
    if ($a.Count -ne $b.Count -or $a.Bytes -ne $b.Bytes) { throw 'Prior install backup does not match (count/bytes)' }
    $rec.PriorCount = $a.Count; $rec.PriorBytes = $a.Bytes
  }
  $rec | ConvertTo-Json | Set-Content (Join-Path $bdir 'deploy.json') -Encoding ascii
  $wroteBackup = $bdir
  Say "Backed up to $bdir (config sha256 $cfgSha$(if ($hadPrior) { ", prior $($rec.PriorCount) files" }))"

  if ($hadPrior) { Remove-Item $dest -Recurse -Force }
  Copy-Item $DistDir $dest -Recurse
  if ((Get-Sha (Join-Path $dest "1.7\Assemblies\$Mod.dll")) -ne $dllSha) { throw 'Installed DLL hash does not match the staged one' }
  $t = Get-Tree $dest
  Say "Installed $dest ($($t.Count) files)"

  if ($configChange) {
    Write-ConfigAtomic $xml $forkId
    Say "ModsConfig.xml: $configChange"
  }
  $rec.ConfigShaAfter = Get-Sha $ConfigPath
  $rec | ConvertTo-Json | Set-Content (Join-Path $bdir 'deploy.json') -Encoding ascii
  Say "Undo with: deploy.ps1 -Undo -BackupDir $bdir$(if ($ConfigPath -ine $liveConfig) { " -ConfigPath $ConfigPath" })"
  Say 'OK'
  exit 0
} catch {
  Say "FAILED: $($_.Exception.Message)"
  if ($wroteBackup) {
    try { Restore-Backup $wroteBackup } catch { Say "Rollback FAILED: $($_.Exception.Message); restore by hand from $wroteBackup" }
  }
  exit 1
}
