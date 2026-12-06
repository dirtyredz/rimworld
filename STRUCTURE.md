# STRUCTURE

RimWorld setup tracker (docs plus owner-approved automation in scripts/mods/): the owner's version, DLCs, mod list/load order and candidate future mods.

## Layout
- `docs/mods/` — dated mod audits (e.g. `2026-12-06-1.7-audit.md`).
- `docs/` — living doc set (ARCHITECTURE, DECISIONS, FEATURES, ROADMAP, GOTCHAS); `docs/items/` is Docket.
- `scripts/mods/` — owner-approved mod changes (`apply.ps1 -DryRun`; backs up saves, edits ModsConfig.xml, never touches Steam subscriptions).
- `.tmp/` — scratch (gitignored): raw research, `mods.csv`, audit build script.

Last full review: none.
