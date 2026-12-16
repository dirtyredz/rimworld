---
id: dk-e0a99c2e
type: task
created: 2026-12-16
status: dropped
since: 2026-12-16
area: layered-loadouts
priority: P2
rank: w
parent:
fixes: []
blocked_by: []
relates: [dk-fef36555]
---
# Layered Loadouts: remove vanilla 'Outfit: Anything' line from the pawn inspect pane

Seen in the S7 game run (2026-12-16, RimWorld 1.7.5041): selecting a pawn shows "Outfit: Anything" in the inspect pane (vanilla apparel policy). With loadouts as the single apparel authority this line should be gone or replaced by the pawn's active loadout/states. Diagnosis found no code in the mod targeting it; plan slice S6a step 6 ("Inspect remaining apparel-policy entry points in-game") deferred it.

Acceptance: pawn inspect pane no longer shows the vanilla outfit/policy entry (or shows the loadout state summary instead); no other apparel-policy entry point remains reachable from the UI (check pawn card, Assign, bills/overview). Verify in the next in-game run (dk-fef36555).

## Notes

### 2026-12-16T20:45:00.476Z · open · owner

Run 5: still not checked; needs a pawn selected in game; debug spawn tool stayed armed and swallowed portrait clicks.

### 2026-12-16T21:33:28.578Z · open · agent

build-host run 2026-12-16 (evidence .tmp/build-host-test/s17-s24.png): vanilla outfit selector still PRESENT in inspect pane (grey 'Anything' bar; click does nothing). Assign column is removed. Acceptance not met.

### 2026-12-16T21:43:13.329Z · open · agent

Closed as not-a-bug: the two grey bars in the inspect pane are the pawn's current schedule hour ('Anything', InspectPaneFiller.DrawTimetableSetting) and the allowed-area bar ('Unrestricted'); no inspect-pane code reads pawn.outfits. Apparel-policy dialog is only reachable via the removed Assign column.
