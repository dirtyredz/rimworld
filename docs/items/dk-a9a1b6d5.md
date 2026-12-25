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
