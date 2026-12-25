---
id: dk-dac5eadd
type: feature
created: 2026-12-24
status: done
since: 2026-12-24
area: mods
priority: P2
rank: zz
parent:
fixes: []
blocked_by: []
relates: [dk-b4b4d0dd]
---
# Bar Groups: remove colonist count badge from group buttons

Owner, 2026-12-24: 'i dont want to see the numbers of colonists in a group'. Remove the member-count badge from hidden and visible group buttons. Folds in dk-a9a1b6d5 if cheap.

## Notes

### 2026-12-25T04:12:52.864Z · open · agent

Implemented on BarGroups branch dk-dac5eadd-no-counts (f2bc88e): counts removed from group buttons, settings and edit previews, and tooltip. Build clean, 25/25 tests. build-host check: hidden group and tooltip show no count. Not merged, not installed.
