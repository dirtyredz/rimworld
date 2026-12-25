---
id: dk-a9a1b6d5
type: bug
created: 2026-12-24
status: todo
since: 2026-12-24
area: mods
priority: P2
rank: zy
parent:
fixes: []
blocked_by: []
relates: [dk-b4b4d0dd]
---
# Bar Groups v2: names truncate at reduced bar scale; '(1 members)' tooltip

From the v2 build-host validation (9f2d3ba, .tmp/bargroups2-val/VALIDATION.md): at reduced bar scale and 100% size the name strip truncates ('Guard' -> 'Gu...', default 'Group 1'/'Group 2' both 'Gr...'). Tooltip reads '(1 members)'.

## Notes

### 2026-12-25T04:12:53.270Z · open · agent

'(1 members)' tooltip fixed in f2bc88e (count dropped). Name truncation NOT fixed: strip is button width + 8px with only 4px spare overhang in the 12px gap; a real fix means removing the eye glyph, widening the gap, or a different label layout (a UI decision). Still seen on build-host as 'Grou...'.

### 2026-12-25T06:55:40.365Z · open · agent

Name truncation addressed in BarGroups b1240b5 (columns widen to 120px). Close after owner confirms in game.
