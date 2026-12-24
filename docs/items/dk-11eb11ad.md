---
id: dk-11eb11ad
type: bug
created: 2026-12-18
status: todo
since: 2026-12-18
area: LayeredLoadouts
priority: P3
rank: zzt
parent:
fixes: []
blocked_by: []
relates: [dk-67aa6506]
---
# Loadout column truncates loadout name to '...' at 1024x768

Seen in the build-host in-game test (2026-12-18): at 1024x768 the Assign/Loadout column is too narrow for its dropdown, so Custom shows as '...' and a named loadout as 'S...'. Cosmetic; user must open the dropdown to see which loadout a pawn has. Evidence: .tmp/build-host-premade-test/t11.png.
