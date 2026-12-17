---
id: dk-6f2ca77c
type: bug
created: 2026-12-16
status: todo
since: 2026-12-16
area: layered-loadouts
priority: P3
rank: zt
parent:
fixes: []
blocked_by: []
relates: []
---
# LL: load warnings 'could not resolve Tag_N / LoadoutState-N' (LoadoutElement.ExposeData) and leftover Inventory.LoadoutManager (Compositable Loadouts) save entry error

Seen on every load in the owner's Logs\ (diagnosis .tmp/diag-inventory/report.md). Likely stale references to deleted tags/states and a leftover CL game component in the save. Investigate cleanup/migration (quiet the warning for deleted refs; drop the CL entry safely).
