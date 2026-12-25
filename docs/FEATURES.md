# Features
- Bar Groups (`mods/BarGroups`) lets players group colonists, select members on the current map and hide or show their portraits on the colonist bar. Groups persist per save. The mod never writes pawn settings.
- 1.7 mod audit (docs/mods/2026-12-06-1.7-audit.md).
- Mod-application workflow: backup, deactivate removed mods, activate Keyz' Allow Utilities once installed (`scripts/mods/apply.ps1 -DryRun`).
- Added 2026-12-07 (owner request): Land Fill (Mlie.LandFill, build soils/bridges over water), Colony Manager Redux (ilyvion.colonymanagerredux) + its dependency ilyvion's Laboratory; all 1.7-tagged. Deduped keyz182.KeyzAllowUtilities in ModsConfig.xml.
- Layered Loadouts (`mods/LayeredLoadouts`, fork of Compositable Loadouts, 1.7 only). Built and unit-tested: S1 fork identity, S2 build/deploy/test scripts, S3 pawn state sets, S4 Cold/Hot temperature driver, S5 loadout-as-apparel-authority, S6a-c UI (overview, tag editor, state badges, temperature settings, panic, alerts), S9 CL import. Not yet run in game: S7 smoke pending, so no in-game result is claimed.
- Bar Groups v2 (dk-b4b4d0dd): group buttons sized from the colonist portrait (100-200%, mod setting), 16 original icons or the name initial, per-group name/icon/colour, eye strip to hide/show.
