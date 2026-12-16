# Architecture
Source of truth for the setup is read from the install: game `C:\Program Files (x86)\Steam\steamapps\common\RimWorld` (Version.txt), workshop `...\steamapps\workshop\content\294100`, config `%USERPROFILE%\AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios\Config\ModsConfig.xml`.

## Write edge
Two components write to the install. Both refuse while RimWorld runs, never touch Steam subscriptions (owner-only) or Workshop content, and preview with `-DryRun`.

- `scripts/mods/apply.ps1` (historical mod-list changes): backs up Saves + ModsConfig.xml to `.tmp/backups/<stamp>` (gitignored), then edits the activeMods list in ModsConfig.xml.
- `scripts/mods/deploy.ps1` (owner mods): backs up ModsConfig.xml + any prior installed copy to `.tmp/backups/<stamp>` (with `deploy.json`) and verifies it, copies the staged package to `RimWorld\Mods\<Mod>`, and with `-Activate` swaps CL's active entry (`wiri.compositableloadouts`, matched case-insensitively) for the fork's packageId in place, or appends after dependencies when CL is absent, through a validated temp file and an atomic replace. A failure after writes rolls back from the backup. `-Undo` restores the backup and refuses if ModsConfig.xml changed since. `-DryRun` only warns when the game is running.

## Build edge
`scripts/mods/build.ps1` builds `mods/<Mod>/Source/<Mod>.csproj` in Release into `.tmp/build/<Mod>`, stages `.tmp/dist/<Mod>` (shared content + `1.7` + exactly one DLL) and reads it back. Game and Harmony DLLs are references only. `scripts/mods/test.ps1` exercises deploy, activate and undo against copies of the live ModsConfig.xml under `.tmp/test/`.
