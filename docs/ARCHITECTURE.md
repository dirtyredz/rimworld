# Architecture
No code. Source of truth for the setup is read from the install: game `C:\Program Files (x86)\Steam\steamapps\common\RimWorld` (Version.txt), workshop `...\steamapps\workshop\content\294100`, config `%USERPROFILE%\AppData\LocalLow\Ludeon Studios\RimWorld by Ludeon Studios\Config\ModsConfig.xml`.

## Write edge
`scripts/mods/apply.ps1` is the only component that writes to the install: it refuses while RimWorld runs, backs up Saves + ModsConfig.xml to `.tmp/backups/<stamp>` (gitignored), then edits the activeMods list in ModsConfig.xml. It never touches Steam subscriptions (owner-only). `-DryRun` previews.
