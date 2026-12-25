# STRUCTURE

RimWorld setup tracker (docs plus owner-approved automation in scripts/mods/): the owner's version, DLCs, mod list/load order and candidate future mods.

## Layout
- `docs/mods/` — dated mod audits (e.g. `2026-12-06-1.7-audit.md`).
- `docs/` — living doc set (ARCHITECTURE, DECISIONS, FEATURES, ROADMAP, GOTCHAS); `docs/items/` is Docket.
- `scripts/mods/` — owner-approved mod changes and owner-mod tooling. Scripts run from anywhere, log to `.tmp/logs/` and end OK/FAILED. None touches Steam subscriptions or Workshop content.
  - `-DryRun` on apply, build and deploy writes nothing, including logs. The save check logs its preview. The snapshot preview logs, fetches origin and may write Git objects, but leaves the snapshot branch unchanged.
  - `apply.ps1` — historical mod-list changes (backs up saves, edits ModsConfig.xml).
  - `build.ps1 [-Mod LayeredLoadouts] [-ModDir <path>]` — Release build into `.tmp/build/<Mod>`, staged package in `.tmp/dist/<Mod>`, read back. Mods other than LayeredLoadouts need only `About`; other shared content is copied when present. From a worktree it finds `mods/` in the main checkout.
  - `deploy.ps1 [-Activate] [-Undo]` — install the staged package into `RimWorld\Mods\<Mod>`; `-Activate` swaps CL for the fork in ModsConfig.xml; `-Undo` restores from `.tmp/backups/<stamp>`. Refuses while the game runs.
  - `test.ps1` — deploy/activate/undo checks on copies of the live ModsConfig.xml (never the live file).
  - `check-save-compat.ps1 -Save <path> [-Worktree <path>] [-DryRun]` — game-free save-compat check on a COPY of a .rws: runs the mod's env-gated `SaveCompatTests` (reads the loadout section as XML, then the real `LoadoutChoice`/`PawnStates` load logic) and reports whether every pawn maps to Custom with rows unchanged. Cannot prove a real Scribe load.
  - `publish-snapshot.ps1 [-Mod LayeredLoadouts] [-Branch main] [-DryRun]` — builds a public-release snapshot commit (child of the mod's `origin/main`, tree = `-Branch` minus docket/agent/gate files) on local ref `release/snapshot`; prints the diff stat and MATCH/DIFFER vs `origin/main`'s tree. Never pushes; publishing is a separate approved step.
- `scripts/build-host/` — build-host desk-control helper for agent-driven in-game tests (runs from anywhere, `-DryRun`, logs to `.tmp/build-host-test/desk.log`, ends OK/FAILED). The agent drives each test; no scenarios or assertions live here.
  - `desk.ps1 -Verb tunnel-start|tunnel-stop|shot|click|key|type|wait|kill-osk|check-prefs` — thin verbs over the desk-control MCP (tunnel with PID tracking, inline screenshots to `.tmp/build-host-test/`).
  - `desk-lib.ps1` — dot-sourced plumbing (tunnel, token via ssh in memory only, JSON-RPC).
- `mods/<ModName>/` — owner-authored RimWorld mods, each its own git repo; `mods/` is gitignored here (Grounded pattern). First: `mods/LayeredLoadouts/` (Layered Loadouts, fork of Compositable Loadouts, LGPL-3.0). Also `mods/BarGroups/` (Bar Groups: colonist groups on the colonist bar).
- `docs/plans/` — plans (e.g. `loadout-mod-research.md`, `loadout-fork.md`).
- `docs/mockups/layered-loadouts-v2` — owner-approved UI mockups for the mod.
- `docs/mockups/layered-premade-loadouts/` — UI mockups for premade loadouts.
- `docs/mockups/bar-groups-v2/` — UI mockups for Bar Groups v2 (dk-b4b4d0dd).
- `.tmp/` — scratch (gitignored): raw research, `mods.csv`, audit build script; script output in `build/`, `dist/`, `backups/`, `logs/`, `test/`.

Last full review: none.
