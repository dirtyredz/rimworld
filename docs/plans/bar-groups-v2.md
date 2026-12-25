# Bar Groups v2 (dk-b4b4d0dd)

## Chosen scope

All four owner asks kept. Where this differs from the text below, this wins.

- **Kept:** one developer slice (S1–S3 together): `iconKey` with initial fallback, size setting 100–200% of the portrait box, one Edit dialog (name, icon, colour), right-click fix on `+` (dk-22146abf; one line).
- **Kept:** 16 original icons with checked-in SVG sources (cheap, and they are the customization asked for); group name visible under each button and previews only as far as the owner-approved mockups show them.
- **Cut:** pinned resvg and byte-identical checks (reproducibility nobody asked for); separate `GroupAppearance` normalisation tests (keep the initial-fallback test and scaled-layout tests).
- **Cut:** new below-bar wrapping preference, unless the 200% layout test puts `+` off a 1024x768 screen.
- **Cut:** separate pre-change validator run. Baseline is v1 evidence on 821214a: 30 px button against 48 px portraits, no icons, no settings, `+` right-click bug reproduced (`.tmp/bargroups-val/`).
- **Kept, one build-host pass:** v1 save load, sizes at 100% and 200% plus one reduced-bar-scale shot, edit and cancel, smoke of select/hide/add/remove/delete/`+`, relaunch, pawn XML and Work Tab diff, Player.log.

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "i think the rim world mod for grouping colonist missed the mark, the buttons are to small should at the very least be the same size as the colonist boxes potentially bigger" — owner, 2026-12-24 | S2 | Measure group and `+` squares against adjacent portraits on build-host at normal and reduced bar scale. | kept |
| 2 | "(should be adjustable in mod settings)" — owner, 2026-12-24 | S2 | Change size in RimWorld settings, observe the loaded colony and verify persistence after relaunch. | kept |
| 3 | "There is no icons" — owner, 2026-12-24 | S1, S3 | Pick each shipped glyph on a real group and inspect visible and hidden rendering. | kept |
| 4 | "or custimizations for groups" — owner, 2026-12-24 | S3 | Edit two real groups independently, cancel an edit, save and reload. | kept |

## Goal

Give Bar Groups portrait-sized, adjustable buttons and independently editable group names, icons and colours. Preserve v1 saves, grouping behaviour and the guarantee that no pawn settings change.

Diagnosis: none (feature redesign, with the independently reproduced `dk-22146abf` input case recorded in `.tmp/bargroups-val/VALIDATION.md`, screenshot `m09`).

## Placement

Paths relative to `mods/BarGroups/` unless indicated.

| File | Responsibility |
|---|---|
| `Source/Core/GroupAppearance.cs` | Stable glyph keys, initial fallback and palette-index normalization. |
| `Source/Core/Groups.cs`, `Source/BarGroup.cs` | Add `iconKey` to the group and Scribe it. Remove obsolete `IRenameable` plumbing when replacing rename. |
| `Source/BarGroupsComponent.cs` | Commit appearance edits together. Preserve membership and visibility. |
| `Source/Core/StripPlacement.cs` | Extend existing game-free placement with scaled dimensions, row pitch and available-space calculations. |
| `Source/BarGroupsMod.cs`, `Source/BarGroupsSettings.cs` | Verse mod entry/settings page and persisted percentage respectively. Keep Harmony registration solely in `BarGroupsStartup.cs`. |
| `Source/UI/GroupIcon.cs` | Extract palette and icon drawing from `GroupStrip.cs`. Share rendering between strip, editor and settings preview. Cache textures at startup. |
| `Source/UI/GroupStrip.cs` | Adapt live bar geometry, draw controls and dispatch input. |
| `Source/UI/GroupActions.cs`, `Source/UI/Dialog_EditGroup.cs` | Replace Rename menu entry and embedded rename class with a dedicated draft editor. |
| `Source/Art/Icons/*.svg`, `Source/Art/render-icons.ps1`, `Textures/BarGroups/Icons/*.png` | Original vector masters, deterministic exporter and shipped textures. |
| `Languages/English/Keyed/BarGroups.xml` | Settings, editor, glyph names, validation, menu and tooltip strings. |
| `Tests/GroupAppearanceTests.cs`, `Tests/StripPlacementTests.cs` | Game-free appearance and layout coverage. Existing test project links Core automatically. |

## Sequence

**Before S1:** obtain owner approval of `docs/mockups/bar-groups-v2/`. Follow the approved compositions without recreating mockups.

1. **S1 — essential. Appearance and assets.** Preserve the eight palette colours in their current order and the existing raw `colorIndex`, including values beyond seven. Missing or unknown `iconKey` displays the initial. Check in 16 original white-on-transparent SVG glyphs using stable descriptive filenames. Export 128×128 PNGs with a pinned resvg CLI version, fixed dimensions and no external fonts or resources. Document regeneration and verify byte-identical output. Load through `ContentFinder<Texture2D>` once. Switch existing strip rendering to `GroupIcon` before changing geometry.
2. **S2 — essential. Size, placement and input.** Persist an integer percentage through `GetSettings` and Scribe, default 100, clamp and snap to 100–200 in tens. Show the percentage and live preview. `GroupStrip.Place` derives both clickable squares from `bar.Size × percentage / 100`, without applying `Scale` twice. Reserve separate space for the visible hide/show control, name and gaps. Preserve helper clearance, portrait-label clearance and empty-bar fallback. Prefer below-bar placement when beside-bar wrapping would run offscreen. Keep hidden glyph, coloured outline and `MemberCount` legible. Restore GUI state on every return. Consume `+` clicks, creating only on button 0. Preserve group and toggle context menus.
3. **S3 — essential. Editing.** Replace `MenuRename` with `Edit...`. Edit local copies of name, glyph or initial, and palette swatch. Preview changes, reject blank names, commit once on acceptance and discard on Cancel/Escape. Keep creation immediate, with auto-colour and a default glyph for new groups. Leave filtering, selection, single membership and Harmony patches unchanged.

## Tests

- First capture the `dk-22146abf` regression on v1 with an already-grouped colonist selected. Repeat after S2 and compare membership and group count.
- `GroupAppearanceTests.cs` covers missing/unknown keys, initial selection, distinct stable glyph keys and legacy colour wrapping.
- `StripPlacementTests.cs` covers percentage limits and snapping, fractional bar scales, exact fits, one-column wrapping, helper clearance, below-bar fallback, separate toggle bounds and the final `+` at 200%.
- Retain existing membership and filtering tests. Real Scribe compatibility and mouse dispatch belong to build-host validation.

## Verification

From the parent repository, run serially after each slice:

- `scripts/mods/build.ps1 -Mod BarGroups`
- `dotnet test mods/BarGroups/Tests/BarGroups.Tests.csproj`

Check all 16 staged PNGs under `.tmp/dist/BarGroups/Textures/BarGroups/Icons/`. Existing build and load-folder handling already includes them. Use `scripts/mods/deploy.ps1 -Mod BarGroups` for approved deployment with the game closed, without `-Activate`. Never launch RimWorld on build-host.

## Validation

- **Claim:** Adjustable portrait-sized controls and editable group identities work in game while preserving existing saves and pawn settings.
- **Metric:** Button-to-portrait width and height ratios, successful interaction checks, changed pawn-setting blocks and mod exceptions.
- **Method:** Independent `validator` on build-host, RimWorld 1.7, 1024×768, Harmony, Core, Work Tab and Color Coded Mood Bar. Use `scripts/build-host/desk.ps1 -Verb check-prefs`, then desk screenshots and clicks, with the prior validator mouse helper for right-clicks. Load a copy of `.tmp/bargroups-val/BGF-after2.rws` containing six colonists and two v1 groups. Confirm original initials, colours, membership and hidden state. Exercise all four table checks at 100%, 150% and 200%, including helper-visible wrapping and a larger real colony that reduces bar scale. Check right-click `+`, left-create, select, hide/show, add/remove, edit/cancel, delete and relaunch. Compare paused before/after pawn XML and Work Tab priorities using the v1 `cmpf.mjs` procedure. Inspect `Player.log`.
- **Runs:** One deterministic pass per SHA, pre-change baseline before developer dispatch.
- **Target:** Requested size ratios within one screen pixel, all applicable interactions pass, no overlapping controls or inaccessible `+` in tested layouts, zero unintended membership changes, zero pawn-setting differences and zero mod exceptions.
- **Baseline:** pending

## Docs

- Mod `STRUCTURE.md` — register settings, renderer, editor, Core rules and asset generation.
- Mod `README.md`, `About/About.xml` — update controls, customization, sizing and compatibility. Document regeneration in README.
- Parent `docs/FEATURES.md`, `docs/DECISIONS.md` — record v2 capabilities and the global-size/per-save-appearance split.
- Parent `STRUCTURE.md` — register the approved mockup directory. `CLAUDE.md` still describes the first mod as uncreated and is stale against the tree.

## Open questions / assumptions

- Approved mockups govern visual details. Assume a flag glyph for newly created groups, with initial selectable and all v1 groups retaining initials.
- Preserve the existing eight-swatch palette. This limits colour choice while keeping old saves visually stable.
- No new dependencies at runtime, pawn writes, orders, policies, multi-membership or portrait-drawer patches.