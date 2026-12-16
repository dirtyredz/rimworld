# STRUCTURE

RimWorld setup tracker (docs plus owner-approved automation in scripts/mods/): the owner's version, DLCs, mod list/load order and candidate future mods.

## Layout
- `docs/mods/` — dated mod audits (e.g. `2026-12-06-1.7-audit.md`).
- `docs/` — living doc set (ARCHITECTURE, DECISIONS, FEATURES, ROADMAP, GOTCHAS); `docs/items/` is Docket.
- `scripts/mods/` — owner-approved mod changes (`apply.ps1 -DryRun`; backs up saves, edits ModsConfig.xml, never touches Steam subscriptions).
- `mods/<ModName>/` — owner-authored RimWorld mods, each its own git repo; `mods/` is gitignored here (Grounded pattern). Not created yet.
- `docs/plans/` — plans (e.g. `loadout-mod-research.md`).
- `.tmp/` — scratch (gitignored): raw research, `mods.csv`, audit build script.

Last full review: none.
