---
id: dk-9ea1ed27
type: task
created: 2026-12-18
status: todo
since: 2026-12-18
area:
priority: P3
rank: zw
parent:
fixes: []
blocked_by: []
relates: []
---
# LL premade loadouts: resolve converted rows in CustomEdit callback (Chips/Drag/MassAssignment use pre-conversion row indexes)

From structure review (componentization+abstraction P2, mod repo premade-p1 .tmp/review). CustomEdit conversion: have it accept the target row and pass the resolved Custom row to the edit callback instead of 5 call sites mapping indexes. Relates dk-67aa6506.
