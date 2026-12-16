---
id: dk-d68aead7
type: bug
created: 2026-12-16
status: done
since: 2026-12-16
area: layered-loadouts
priority: P1
rank: w
parent:
fixes: []
blocked_by: []
relates: [dk-fef36555]
---
# Layered Loadouts: manual-state toggles in Assign popup do not respond to clicks

Observed 2026-12-16 (game 1.7.5041, LL main ea2bcc8) via desk-control: in the Assign column popup 'MANUAL STATES / <pawn>', clicking the red X or row label on High Archist/Slave/Soldier/Standard, and on the checked Acolyte, did not toggle (about 6 attempts, paused and unpaused, single/double click). The 'Default' button in the same popup worked. Unknown if it is our handler, event consumption, or desk-control click timing. Diagnosis dispatched (code-level). Blocks V3 (manual toggles, panic, save/reload). Screenshot: rimworld/.tmp/desk/2a82cfb83b724994bb4cb018146ef080/1a032e5213594ef2933acf45a239649c.png. Also open question: imported 'Winter' tag gets condition 'any', should it map to Cold?

## Diagnosis 2026-12-16 (code-level, read-only; unconfirmed in game)
Most likely cause: desk-control instant click (down+up in one frame) vs vanilla Widgets.CheckboxLabeled -> ToggleInvisibleDraggable -> ButtonInvisibleDraggable, which reads Input.GetMouseButtonDown/Up per frame and returns Pressed on every GUI pass in that frame; two passes toggle twice, net zero. Default works because it uses event-based Widgets.ButtonInvisible. Mod logic (ToggleManualState/SetManual) is correct. Source: Source/GUI/Dialog_StateChecklist.cs:42-53. Cheapest confirm: real mouse click, or desk-control hold 50-100 ms, or desk-control on any vanilla checkbox.
Fix A (recommended, outside repo): desk-control click holds button >=2 frames. Fix B (optional, ~10 lines): LoadoutStyle.Toggle using Widgets.CheckboxDraw + ButtonInvisible, used at Dialog_StateChecklist.cs:46-47 and 64-65, plus source-scan test in Tests/LoadoutUiTests.cs.
Import: leave Winter condition "any" (CL tags carry no condition; plan line 204 says no implicit behavior). Opt-in map = product question.
