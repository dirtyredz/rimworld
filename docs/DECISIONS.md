# Decisions
- 2026-12-06: Audits are read-only; game, configs and subscriptions change only after owner approval of the list.
- 2026-12-16: Mod development lives in `mods/<ModName>/`, each its own git repo and gitignored here (Grounded pattern); no build/deploy script until the first mod is planned.
- 2026-12-16: Loadout mod is a fork of Compositable Loadouts (option A), `mods/LayeredLoadouts` (own repo, LGPL-3.0, upstream simplyWiri/Loadout-Compositing @8c5d910, history kept). Plan: `docs/plans/loadout-fork.md`.
- 2026-12-16: Layered Loadouts model: per-pawn state sets (manual + automatic Cold/Hot); a tag's conditions are tested against the pawn's active set. Cold/Hot come from a per-map outdoor-temperature tracker with deadbands (hysteresis 5/12 C and 30/24 C). Panic overrides the manual subset only.
- 2026-12-16: The loadout is the single apparel authority: a transpiler on `JobGiver_OptimizeApparel` with two policy checks, enabled only if its IL anchors verify (anchor tests run against the installed DLL).
- 2026-12-16: No save compatibility with Compositable Loadouts (declared incompatible); a one-way, read-only import (S9) maps CL tags, states and pawn rows instead.
- 2026-12-16: Mod csproj targets net8.0 against the `Microsoft.NETCore.App.Ref` 10.0 pack, because only SDK 8 is installed and the game runs .NET 10.
- 2026-12-16: UI follows the owner-approved v2 mockups (`.tmp/mockups/v2`); UI slices routed to Astra (visual).
- 2026-12-24: Bar Groups button size is a global mod setting; group name, icon, colour, membership and visibility stay per save. Never smaller than a portrait (owner, dk-b4b4d0dd).
