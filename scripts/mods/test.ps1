<#
.SYNOPSIS
  Exercise deploy.ps1 (install, -Activate, -Undo, refusals) against COPIES of the real ModsConfig.xml.
.DESCRIPTION
  Works only inside <repo>\.tmp\test\deploy-<stamp>\: a fake staged package, a fake Mods folder and copies of the
  live ModsConfig.xml (read only, never written). Never touches the live config, the game install, Steam or saves.
  Cases: dry run writes nothing; activate replaces CL in place and undo restores the exact bytes; CL absent appends
  after dependencies; CL + fork together is rejected untouched; redeploy over a prior install and undo restores it;
  undo refuses after an unrelated config change.
  Runs from anywhere. Log: <repo>\.tmp\logs\test-<stamp>.log. Ends OK or FAILED.
#>
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$stamp = '{0:yyyyMMdd-HHmmss}' -f (Get-Date)
$log = Join-Path $repo ".tmp\logs\test-$stamp.log"
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null
function Say($m) { $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m; Write-Host $line; Add-Content $log $line -Encoding ascii }

$liveConfig = Join-Path $env:USERPROFILE 'AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios\Config\ModsConfig.xml'
$deploy = Join-Path $PSScriptRoot 'deploy.ps1'
$root = Join-Path $repo ".tmp\test\deploy-$stamp"
$forkId = 'dirtyredz.layeredloadouts'
$clId = 'wiri.compositableloadouts'
$failures = 0

function Check($cond, $what) {
  if ($cond) { Say "  PASS $what" } else { Say "  FAIL $what"; $script:failures++ }
}
function Ids($path) {
  $x = New-Object System.Xml.XmlDocument; $x.Load($path)
  @($x.SelectNodes('//activeMods/li') | ForEach-Object { $_.InnerText.ToLower() })
}
function Sha($path) { (Get-FileHash $path -Algorithm SHA256).Hash }
function New-Case($name, [scriptblock]$editConfig) {
  $d = Join-Path $root $name
  New-Item -ItemType Directory -Force (Join-Path $d 'Mods'), (Join-Path $d 'backups') | Out-Null
  $cfg = Join-Path $d 'ModsConfig.xml'
  Copy-Item $liveConfig $cfg
  $x = New-Object System.Xml.XmlDocument; $x.PreserveWhitespace = $true; $x.Load($cfg)
  # The live config may already have the fork active; the copy always starts from the CL-active baseline.
  $nodes = @($x.SelectNodes('//activeMods/li'))
  if (-not ($nodes | Where-Object { $_.InnerText -ieq $clId })) {
    $f = $nodes | Where-Object { $_.InnerText -ieq $forkId } | Select-Object -First 1
    if ($f) { $f.InnerText = 'Wiri.compositableloadouts' }
  }
  if ($editConfig) { & $editConfig $x }
  $x.Save($cfg)
  $d
}
function Run-Deploy($d, [string[]]$extra) {
  $args2 = @('-NoProfile', '-File', $deploy, '-DistDir', (Join-Path $root 'dist\LayeredLoadouts'), '-ModsDir', (Join-Path $d 'Mods'),
    '-ConfigPath', (Join-Path $d 'ModsConfig.xml'), '-BackupRoot', (Join-Path $d 'backups')) + $extra
  $ErrorActionPreference = 'Continue'
  & powershell @args2 2>&1 | ForEach-Object { Say "    | $_" }
  $code = $LASTEXITCODE
  $ErrorActionPreference = 'Stop'
  $code
}

try {
  Say "test.ps1 start; work dir $root"
  if (-not (Test-Path $liveConfig)) { throw "Missing $liveConfig" }
  $liveSha = Sha $liveConfig
  $liveIds = Ids $liveConfig

  # Fake staged package: deploy.ps1 only reads About.xml and copies files.
  $dist = Join-Path $root 'dist\LayeredLoadouts'
  New-Item -ItemType Directory -Force (Join-Path $dist 'About'), (Join-Path $dist '1.7\Assemblies') | Out-Null
  @"
<?xml version="1.0" encoding="utf-8"?>
<ModMetaData><packageId>dirtyredz.layeredloadouts</packageId>
<modDependencies><li><packageId>brrainz.harmony</packageId></li></modDependencies></ModMetaData>
"@ | Set-Content (Join-Path $dist 'About\About.xml') -Encoding ascii
  [IO.File]::WriteAllBytes((Join-Path $dist '1.7\Assemblies\LayeredLoadouts.dll'), [byte[]](1..64))

  Say 'Case: dry run writes nothing'
  $d = New-Case 'dryrun' $null
  $before = @(Get-ChildItem $d -Recurse -File).Count
  Check ((Run-Deploy $d @('-Activate', '-DryRun')) -eq 0) 'dry run exits 0'
  Check (@(Get-ChildItem $d -Recurse -File).Count -eq $before) 'no files written'

  Say 'Case: activate replaces CL in place, undo restores'
  $d = New-Case 'replace' $null
  $cfg = Join-Path $d 'ModsConfig.xml'; $orig = Sha $cfg; $origIds = Ids $cfg
  $clAt = [array]::IndexOf($origIds, $clId)
  Check ($clAt -ge 0) 'live config has CL active (precondition)'
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'deploy -Activate exits 0'
  $newIds = Ids $cfg
  Check ($newIds.Count -eq $origIds.Count -and $newIds[$clAt] -eq $forkId) 'fork took CL slot'
  Check (@($newIds | Where-Object { $_ -eq $clId }).Count -eq 0) 'CL no longer active'
  $others = for ($i = 0; $i -lt $origIds.Count; $i++) { if ($i -ne $clAt -and $origIds[$i] -ne $newIds[$i]) { $i } }
  Check (-not $others) 'all other entries unchanged'
  Check (Test-Path (Join-Path $d 'Mods\LayeredLoadouts\1.7\Assemblies\LayeredLoadouts.dll')) 'package installed'
  Check ((Run-Deploy $d @('-Undo')) -eq 0) 'undo exits 0'
  Check ((Sha $cfg) -eq $orig) 'config bytes restored'
  Check (-not (Test-Path (Join-Path $d 'Mods\LayeredLoadouts'))) 'install removed (no prior)'

  Say 'Case: CL absent appends after dependencies'
  $d = New-Case 'append' { param($x) $n = @($x.SelectNodes('//activeMods/li') | Where-Object { $_.InnerText -ieq $clId }); foreach ($i in $n) { [void]$i.ParentNode.RemoveChild($i) } }
  $cfg = Join-Path $d 'ModsConfig.xml'; $orig = Sha $cfg
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'deploy -Activate exits 0'
  $ids = Ids $cfg
  Check ($ids[-1] -eq $forkId -and [array]::IndexOf($ids, 'brrainz.harmony') -lt ($ids.Count - 1)) 'fork appended after harmony'
  Check ((Run-Deploy $d @('-Undo')) -eq 0 -and (Sha $cfg) -eq $orig) 'undo restores config'

  Say 'Case: CL + fork together is rejected'
  $d = New-Case 'duplicate' { param($x) $l = $x.SelectSingleNode('//activeMods'); $li = $x.CreateElement('li'); $li.InnerText = $forkId; [void]$l.AppendChild($li) }
  $cfg = Join-Path $d 'ModsConfig.xml'; $orig = Sha $cfg
  Check ((Run-Deploy $d @('-Activate')) -ne 0) 'deploy refuses'
  Check ((Sha $cfg) -eq $orig -and -not (Test-Path (Join-Path $d 'Mods\LayeredLoadouts'))) 'nothing changed'

  Say 'Case: redeploy over a prior install, undo restores it'
  $d = New-Case 'prior' $null
  $cfg = Join-Path $d 'ModsConfig.xml'; $liveIds = Ids $cfg
  Check ((Run-Deploy $d @()) -eq 0) 'first deploy (no activate)'
  $marker = Join-Path $d 'Mods\LayeredLoadouts\prior-marker.txt'
  'prior' | Set-Content $marker -Encoding ascii
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'second deploy -Activate'
  Check (-not (Test-Path $marker)) 'prior install replaced'
  Check ((Run-Deploy $d @('-Undo')) -eq 0) 'undo exits 0'
  Check ((Test-Path $marker) -and (Ids $cfg)[[array]::IndexOf($liveIds, $clId)] -eq $clId) 'prior install and CL restored'

  Say 'Case: undo refuses after an unrelated config change'
  $d = New-Case 'drift' $null
  $cfg = Join-Path $d 'ModsConfig.xml'
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'deploy -Activate exits 0'
  Add-Content $cfg '<!-- changed -->' -Encoding ascii
  $drifted = Sha $cfg
  Check ((Run-Deploy $d @('-Undo')) -ne 0 -and (Sha $cfg) -eq $drifted) 'undo refuses and leaves config alone'

  Say 'Case: undo for another -Mod does not touch this install'
  $d = New-Case 'othermod' $null
  $cfg = Join-Path $d 'ModsConfig.xml'
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'deploy -Activate exits 0'
  $afterDeploy = Sha $cfg
  Check ((Run-Deploy $d @('-Undo', '-Mod', 'OtherMod')) -ne 0) 'undo -Mod OtherMod refuses'
  Check ((Test-Path (Join-Path $d 'Mods\LayeredLoadouts\About\About.xml')) -and (Sha $cfg) -eq $afterDeploy) 'install and config untouched'

  Say 'Case: undo refuses a damaged backup before changing anything'
  $d = New-Case 'badbackup' $null
  $cfg = Join-Path $d 'ModsConfig.xml'
  Check ((Run-Deploy $d @()) -eq 0) 'first deploy'
  Check ((Run-Deploy $d @('-Activate')) -eq 0) 'second deploy -Activate'
  $afterDeploy = Sha $cfg
  $newest = Get-ChildItem (Join-Path $d 'backups') -Directory | Sort-Object Name | Select-Object -Last 1
  Remove-Item (Join-Path $newest.FullName 'prior') -Recurse -Force
  Check ((Run-Deploy $d @('-Undo', '-DryRun')) -ne 0) 'undo -DryRun refuses'
  Check ((Run-Deploy $d @('-Undo')) -ne 0) 'undo refuses'
  Check ((Test-Path (Join-Path $d 'Mods\LayeredLoadouts\About\About.xml')) -and (Sha $cfg) -eq $afterDeploy) 'install and config untouched'

  Say 'Case: undo refuses when the installed package is not the deployed one'
  $d = New-Case 'newerinstall' $null
  $cfg = Join-Path $d 'ModsConfig.xml'; $orig = Sha $cfg
  Check ((Run-Deploy $d @()) -eq 0) 'deploy (no activate)'
  $installedDll = Join-Path $d 'Mods\LayeredLoadouts\1.7\Assemblies\LayeredLoadouts.dll'
  [IO.File]::WriteAllBytes($installedDll, [byte[]](5..70))
  $newer = Sha $installedDll
  Check ((Run-Deploy $d @('-Undo')) -ne 0) 'undo refuses'
  Check ((Test-Path $installedDll) -and (Sha $installedDll) -eq $newer -and (Sha $cfg) -eq $orig) 'newer install left alone'

  Check ((Sha $liveConfig) -eq $liveSha) 'live ModsConfig.xml untouched'
  if ($failures) { throw "$failures check(s) failed" }
  Remove-Item $root -Recurse -Force
  Say 'OK'
  exit 0
} catch {
  Say "FAILED: $($_.Exception.Message) (work dir kept: $root)"
  exit 1
}
