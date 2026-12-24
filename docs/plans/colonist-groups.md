# Bar Groups: simple colonist groups on the colonist bar (dk-7329dfd6)

## Owner asks (verbatim)
| # | Ask | Plan |
|---|---|---|
| 1 | "For Rim world I want a simple colonist Grouping mod" | own small mod `mods/BarGroups` |
| 2 | "it causes issue with my work setups and tried to applies alot to the group" (the linked mod, [LTO] Colony Groups) | the mod writes nothing on pawns: no work, schedule, policy, outfit, area or drafting changes |
| 3 | "I just want the top bar grouping icons, hiding, and selecting that group" | the three features below, nothing else |

## Chosen scope
- **Kept:** RimWorld 1.7, Harmony, no HugsLib. Own name, code and art (no copying from the linked mod).
- **Kept:** groups saved per save game (GameComponent): id, name, color, collapsed, member pawns. A pawn is in at most one group.
- **Kept:** one small icon per group at the top colonist bar, plus a "+" to make a group from the selected colonists. Left click selects all the group's colonists on the current map. A visible, discoverable way to hide/show the group (collapse toggle) and a right-click menu: hide/show, add selected, remove selected, rename, delete.
- **Kept:** a hidden group's portraits leave the colonist bar; its icon stays and shows it is hidden with the member count. Hiding never affects the pawns themselves.
- **Cut:** group orders, work/policy/outfit/schedule assignment, portrait restyling, multi-group membership, cross-map management window, custom icon art, mod settings page (add only if a feature needs it). Not asked.
- **Compatibility targets (owner's list):** Fluffy Work Tab (`arof.fluffy.worktab.continued`), Color Coded Mood Bar (`crashm.colorcodedmoodbar.11`, patches the colonist bar), RimHUD. Removing the mod from a save must load without red errors beyond the normal missing-component notice.

## Felt target
Make a group from a selection, hide it, show it and select it, each in one or two clicks, with no setup screen. Compared with: [LTO] Colony Groups (does far more), Owl's Colonist Bar (WIP collapse arrows), the vanilla bar (no groups).

## Build
`mods/BarGroups` is its own local git repo (like LayeredLoadouts, no remote yet). `Source/BarGroups.csproj` follows `mods/LayeredLoadouts/Source/LayeredLoadouts.csproj` (RimWorldDir/HarmonyDir properties) so `scripts/mods/build.ps1 -Mod BarGroups` and `deploy.ps1 -Mod BarGroups` work unchanged or with the smallest generalisation. `About`, `Languages/English/Keyed`, `LICENSE`-free unless needed, `STRUCTURE.md`, `README.md`, `Tests/` for the game-free logic (membership, visible-entry filtering).

## Validation
- **Claim:** the three features work in game, and using them changes no per-colonist work setup.
- **Metric:** (a) on screen: create a group from a selection; icon appears; hide removes those portraits and only those; show restores; left click selects exactly the members; save, relaunch, load keeps groups and hidden state. (b) In the save XML, every colonist's `workSettings`, `timetable`, outfit/drug/food/reading policy, area and `drafter` state, plus Work Tab's saved priorities, are identical before and after all group actions (game paused throughout).
- **Method:** the `validator` agent drives the real game on build-host (Core only plus Harmony, the mod, and Work Tab and Color Coded Mood Bar copied from build-host's Workshop folder into build-host's local Mods). No windowed tests on build-host.
- **Target:** all of (a) pass; zero differences in (b); no exceptions from the mod in Player.log.
- **Baseline:** save taken before the first group action (same session, same colony); without the mod the bar has no groups.
