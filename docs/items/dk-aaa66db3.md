---
id: dk-aaa66db3
type: bug
created: 2026-12-25
status: done
since: 2026-12-25
area: mods
priority: P1
rank: zt
parent:
fixes: []
blocked_by: []
relates: [dk-a9a1b6d5]
---
# Bar Groups: hidden groups go black, icons change size, names cut off by the eye toggle

Owner report 2026-12-25, verbatim: "rimworld icons are changeing size and background goes black when hidden, that shouldent be happening. also i cant read the names of the group, the eye ball needs to shift somehwere else"

## Notes

### 2026-12-25T06:55:39.121Z · open · agent

Fixed in BarGroups b1240b5 (local main, not pushed or installed). Build clean, 28 tests pass, review PASS. No dim on hidden tiles. Awaiting owner in-game check after install.

### 2026-12-25T06:59:19.597Z · open · agent

b1240b5 installed on build-host 2026-12-25 (backup .tmp/backups/20261225-005912-192). Awaiting owner in-game check.

### 2026-12-25T07:06:24.119Z · open · agent

Owner: remove the eye toggle. Done in BarGroups ec280be (pushed; repo now public). Hidden state = dimmed struck-through name. Build clean, 28 tests, review PASS. Not installed yet; the installed copy is b1240b5.

### 2026-12-25T07:35:11.443Z · open · agent

ec280be (no eye toggle) installed on build-host (backup .tmp/backups/20261225-013501-590). Awaiting owner in-game check.

### 2026-12-25T16:54:36.741Z · open · agent

Owner checked in game 2026-12-25 via Mailbox: All good (ec280be).
