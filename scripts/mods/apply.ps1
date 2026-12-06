<#
.SYNOPSIS
  Apply the owner-approved 1.7 mod changes (dk-aa8eab53) to ModsConfig.xml.
.DESCRIPTION
  1. Refuses to run while RimWorld is running.
  2. Backs up Saves + ModsConfig.xml to <repo>\.tmp\backups\<timestamp> (gitignored).
  3. Deactivates the removed mods.
  4. Activates Keyz' Allow Utilities (workshop 3524716849) in Allow Tool's old slot, once it is installed.
  Does NOT subscribe/unsubscribe on Steam (needs the owner's account).
  Re-runnable. Use -DryRun to see what would change without writing anything.
#>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$logDir = Join-Path $repo '.tmp\logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$log = Join-Path $logDir ("apply-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))
function Say($m) { $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $m; $line; Add-Content $log $line }

$data = Join-Path $env:USERPROFILE 'AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios'
$cfg = Join-Path $data 'Config\ModsConfig.xml'
$saves = Join-Path $data 'Saves'
$workshop = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\294100'
$remove = @('jecrell.doorsexpanded', 'weilbyte.snapout', 'rah.rvte', 'unlimitedhugs.allowtool', 'unlimitedhugs.hugslib')
$addDir = '3524716849'   # Keyz' Allow Utilities
$after = 'unlimitedhugs.allowtool'
$anchor = 'vanillaexpanded.vfearchitect'   # followed Allow Tool in the owner's list

try {
  Say "apply.ps1 start (DryRun=$([bool]$DryRun)); log $log"
  if (Get-Process RimWorldWin64 -ErrorAction SilentlyContinue) { throw 'RimWorld is running; close it first (not killing it).' }
  if (Get-Process RimWorld* -ErrorAction SilentlyContinue) { throw 'A RimWorld process is running; close it first.' }
  if (-not (Test-Path $cfg)) { throw "Missing $cfg" }

  $xml = New-Object System.Xml.XmlDocument
  $xml.PreserveWhitespace = $true
  $xml.Load($cfg)
  $list = $xml.SelectSingleNode('//activeMods')
  $items = @($list.SelectNodes('li'))
  $ids = $items | ForEach-Object { $_.InnerText }

  # Add target packageId, if installed
  $addId = $null
  $about = Join-Path $workshop "$addDir\About\About.xml"
  if (Test-Path $about) {
    $addId = ([xml](Get-Content $about -Raw -Encoding UTF8)).ModMetaData.packageId
    Say "Allow Utilities installed, packageId $addId"
    $deps = ([xml](Get-Content $about -Raw -Encoding UTF8)).ModMetaData.modDependencies.li | ForEach-Object { $_.packageId }
    foreach ($d in $deps) { if ($d -and ($ids -inotcontains $d)) { Say "WARNING: dependency not active: $d" } }
  } else { Say "Allow Utilities ($addDir) not installed yet: subscribe in Steam, then re-run." }

  $stamp = "{0:yyyyMMdd-HHmmss}" -f (Get-Date)
  $backup = Join-Path $repo ".tmp\backups\$stamp"
  if ($DryRun) { Say "DRY: would back up Saves and ModsConfig.xml to $backup" }
  else {
    New-Item -ItemType Directory -Force $backup | Out-Null
    Copy-Item $cfg $backup
    if (Test-Path $saves) { Copy-Item $saves (Join-Path $backup 'Saves') -Recurse }
    Say "Backed up to $backup"
  }

  $insertAt = ($ids | ForEach-Object { $_.ToLower() }).IndexOf($after)
  foreach ($r in $remove) {
    $n = $items | Where-Object { $_.InnerText -ieq $r } | Select-Object -First 1
    if ($n) { if ($DryRun) { Say "DRY: would deactivate $r" } else { $list.RemoveChild($n) | Out-Null; Say "Deactivated $r" } }
    else { Say "Already inactive: $r" }
  }
  if ($addId -and ($ids -inotcontains $addId)) {
    if ($DryRun) { Say "DRY: would activate $addId" }
    else {
      $li = $xml.CreateElement('li'); $li.InnerText = $addId
      $cur = @($list.SelectNodes('li'))
      $pos = [Math]::Min([Math]::Max($insertAt, 0), $cur.Count)
      # insertAt counted before removals; place before the node that followed Allow Tool's old slot among survivors
      $ref = $null
      if ($insertAt -ge 0) {
        for ($k = $insertAt + 1; $k -lt $items.Count; $k++) { if ($remove -inotcontains $items[$k].InnerText) { $ref = $items[$k]; break } }
      } else {
        # Allow Tool already removed: fall back to the node that followed it (never the top of the list, it needs Harmony first)
        $ref = $items | Where-Object { $_.InnerText -ieq $anchor } | Select-Object -First 1
      }
      if ($ref) { $list.InsertBefore($li, $ref) | Out-Null } else { $list.AppendChild($li) | Out-Null }
      Say "Activated $addId before $(if ($ref) { $ref.InnerText } else { 'end of list' })"
    }
  }
  if (-not $DryRun) { $xml.Save($cfg); Say 'Saved ModsConfig.xml' }
  Say 'OK'
} catch {
  Say "FAILED: $($_.Exception.Message)"
  exit 1
}
