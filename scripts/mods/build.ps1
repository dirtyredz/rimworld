<#
.SYNOPSIS
  Build an owner mod (default LayeredLoadouts) in Release and stage a clean package under <repo>\.tmp\dist\<Mod>.
.DESCRIPTION
  1. Checks the .NET SDK (the mod csproj targets net8.0 against the game's net10 reference pack, so SDK 8+ builds it)
     and the referenced game and Harmony assemblies.
  2. Runs dotnet build -c Release with the output redirected to <repo>\.tmp\build\<Mod> (the mod checkout's own
     1.7\Assemblies is left alone).
  3. Stages <repo>\.tmp\dist\<Mod>: About, Defs, Languages, Patches, Textures, LoadFolders.xml, LICENSE, NOTICE.md,
     any 1.7 content, and exactly one <Mod>.dll in 1.7\Assemblies.
  4. Reads the staged package back: every XML parses, About.xml packageId, exactly one DLL, its assembly name/version.
  Never touches the game install, ModsConfig.xml, Steam or Workshop. Runs from anywhere.
  Log: <repo>\.tmp\logs\build-<stamp>.log. Ends OK or FAILED.
.PARAMETER Mod     Mod name; the csproj is <ModDir>\Source\<Mod>.csproj. Default LayeredLoadouts.
.PARAMETER ModDir  Mod checkout. Default <repo>\mods\<Mod>, else the main checkout's mods\<Mod> (when run from a worktree).
.PARAMETER DryRun  Check prerequisites and report what would be built and staged; zero writes (no log either).
#>
param([string]$Mod = 'LayeredLoadouts', [string]$ModDir, [switch]$DryRun)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$stamp = '{0:yyyyMMdd-HHmmss}' -f (Get-Date)
$log = Join-Path $repo ".tmp\logs\build-$stamp.log"
function Say($m) {
  $line = '[{0:HH:mm:ss}] {1}' -f (Get-Date), $m
  Write-Host $line
  if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null; Add-Content $log $line -Encoding ascii }
}

$gameDir = 'C:\Program Files (x86)\Steam\steamapps\common\RimWorld'
$harmonyDir = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\294100\2009463077\1.7\Assemblies'
$shared = @('About', 'Defs', 'Languages', 'Patches', 'Textures', 'LoadFolders.xml', 'LICENSE', 'NOTICE.md')

function Resolve-ModDir {
  if ($ModDir) { return $ModDir }
  $local = Join-Path $repo "mods\$Mod"
  if (Test-Path $local) { return $local }
  $common = & git -C $repo rev-parse --path-format=absolute --git-common-dir 2>$null
  if ($LASTEXITCODE -eq 0 -and $common) { return Join-Path (Split-Path $common) "mods\$Mod" }
  return $local
}

try {
  Say "build.ps1 start (Mod=$Mod, DryRun=$([bool]$DryRun))$(if (-not $DryRun) { "; log $log" })"
  $ModDir = Resolve-ModDir
  $csproj = Join-Path $ModDir "Source\$Mod.csproj"
  if (-not (Test-Path $csproj)) { throw "Missing $csproj" }
  Say "Project $csproj"

  if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { throw 'dotnet not found; install the .NET SDK 8 or later (https://dotnet.microsoft.com/download), then re-run.' }
  $sdks = @(& dotnet --list-sdks)
  if ($LASTEXITCODE -ne 0) { throw "dotnet --list-sdks failed (exit $LASTEXITCODE)" }
  $usable = @($sdks | Where-Object { $_ -match '^(\d+)\.' -and [int]$Matches[1] -ge 8 })
  if ($usable.Count -eq 0) { throw "No .NET SDK 8+ found (have: $($sdks -join '; ')). The csproj targets net8.0 with the net10 reference pack." }
  Say "SDKs: $($usable -join '; ')"

  foreach ($ref in @((Join-Path $gameDir 'Assembly-CSharp.dll'), (Join-Path $gameDir 'UnityStubs.dll'), (Join-Path $harmonyDir '0Harmony.dll'))) {
    if (-not (Test-Path $ref)) { throw "Missing reference $ref" }
    Say "Reference $ref"
  }
  # LayeredLoadouts must ship all shared content; other mods ship whichever they have.
  $required = if ($Mod -eq 'LayeredLoadouts') { $shared } else { @('About') }
  foreach ($s in $required) { if (-not (Test-Path (Join-Path $ModDir $s))) { throw "Missing package content $s in $ModDir" } }

  $out = Join-Path $repo ".tmp\build\$Mod"
  $dist = Join-Path $repo ".tmp\dist\$Mod"
  if ($DryRun) {
    Say "DRY: would run dotnet build -c Release with output $out"
    Say "DRY: would stage $($shared -join ', ') + 1.7\Assemblies\$Mod.dll into $dist"
    Say 'OK'
    exit 0
  }

  if (Test-Path $out) { Remove-Item $out -Recurse -Force }
  $ErrorActionPreference = 'Continue'   # native stderr must not become a terminating error in PS 5.1
  & dotnet build $csproj -c Release --nologo -v minimal "-p:OutputPath=$out\" "-p:RimWorldDir=$gameDir" "-p:HarmonyDir=$harmonyDir" 2>&1 | ForEach-Object { Say "  $_" }
  $code = $LASTEXITCODE
  $ErrorActionPreference = 'Stop'
  if ($code -ne 0) { throw "dotnet build failed (exit $code)" }
  $built = Join-Path $out "$Mod.dll"
  if (-not (Test-Path $built)) { throw "Build produced no $built" }

  if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
  New-Item -ItemType Directory -Force $dist | Out-Null
  foreach ($s in $shared) { $src = Join-Path $ModDir $s; if (Test-Path $src) { Copy-Item $src $dist -Recurse } }
  $verSrc = Join-Path $ModDir '1.7'
  $verDst = Join-Path $dist '1.7'
  New-Item -ItemType Directory -Force $verDst | Out-Null
  if (Test-Path $verSrc) { Get-ChildItem $verSrc | Where-Object { $_.Name -ne 'Assemblies' } | ForEach-Object { Copy-Item $_.FullName $verDst -Recurse } }
  New-Item -ItemType Directory -Force (Join-Path $verDst 'Assemblies') | Out-Null
  Copy-Item $built (Join-Path $verDst 'Assemblies')
  Say "Staged $dist"

  # Read back
  $dlls = @(Get-ChildItem $dist -Recurse -Filter *.dll)
  if ($dlls.Count -ne 1 -or $dlls[0].FullName -ne (Join-Path $verDst "Assemblies\$Mod.dll")) { throw "Expected exactly one DLL at 1.7\Assemblies\$Mod.dll, found: $($dlls.FullName -join ', ')" }
  $an = [Reflection.AssemblyName]::GetAssemblyName($dlls[0].FullName)
  if ($an.Name -ne $Mod) { throw "Staged DLL assembly name is $($an.Name), expected $Mod" }
  $hash = (Get-FileHash $dlls[0].FullName -Algorithm SHA256).Hash
  Say "DLL $($an.Name) $($an.Version) sha256 $hash"
  $xmls = @(Get-ChildItem $dist -Recurse -Filter *.xml)
  foreach ($x in $xmls) {
    try { $null = [xml](Get-Content $x.FullName -Raw -Encoding UTF8) } catch { throw "Staged XML does not parse: $($x.FullName): $($_.Exception.Message)" }
  }
  $packageId = ([xml](Get-Content (Join-Path $dist 'About\About.xml') -Raw -Encoding UTF8)).ModMetaData.packageId
  if (-not $packageId) { throw 'Staged About.xml has no packageId' }
  $files = @(Get-ChildItem $dist -Recurse -File)
  Say "Read back: $($xmls.Count) XML files parse, packageId $packageId, $($files.Count) files total"
  Say 'OK'
  exit 0
} catch {
  Say "FAILED: $($_.Exception.Message)"
  exit 1
}
