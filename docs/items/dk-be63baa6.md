---
id: dk-be63baa6
type: task
created: 2026-12-18
status: todo
since: 2026-12-18
area: LayeredLoadouts
priority: P2
rank: zw
parent:
fixes: []
blocked_by: []
relates: [dk-67aa6506, dk-05495bce]
---
# Layered Loadouts: public release with premade Loadouts (snapshot child of origin/main, then Nexus/Workshop)

Release steps (owner approval needed to publish): in-game rename checklist (agent-driven on build-host), gate review dk-05495bce, version bump/changelog, scripts/mods/build.ps1 package + LGPL/source check, scripts/mods/publish-snapshot.ps1 (child of origin/main, tree = main minus docket.json and docs/items; never pushes), separate approved push + tag, Nexus/Workshop upload is an owner step (no PublishedFileId yet).

## Notes

### 2026-12-19T01:01:54.050Z · open · agent

ON HOLD 2026-12-18 (owner via Skippy): publish of 0.10.0 held, keep local; waiting on the owner's play-test. release/prep-premade @ 9b3ff9f stays unmerged, unpushed, untagged. Resume: owner approves -> ff-merge branch, run publish-snapshot.ps1 (non-dry), separate approved push + tag, Nexus/Workshop upload.
