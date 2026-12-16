# Layered Loadouts — fork plan (Compositable Loadouts fork)

Status: APPROVED by owner 2026-12-16 ("Approve the Layered Loadouts plan, but pull the CL loadout import (S9) into scope so my existing loadouts carry over. Build it.") Slice order S1-S7 then S9. Dwell stays deferred.

## Chosen scope
Build only this; everything below the line ("Full draft") is reference. No Owner-asks row is narrowed or dropped (rows 1-4 kept; row 4's S9 clause is conditional, "if S9 ships").

| Item | Decision | Why |
|---|---|---|
| S1 fork: clone with history, upstream remote + SHA, rename packageId/name/assembly/Harmony id, `incompatibleWith` CL, keep LICENSE + credits + short NOTICE.md, compiling 1.7 baseline | KEPT (lite) | Core ask 1/3; LGPL compliance. Deep rename (CL_* defs, Scribe ids), runtime co-activation detector, texture rights audit, upstream-merge process: deferred |
| S2 build/deploy: `scripts/mods/build.ps1` + `deploy.ps1` (-DryRun, -Activate, -Undo, refuse while RimWorld runs, back up ModsConfig.xml + prior install) + small test.ps1 | KEPT (lite) | Ask 3. No `apply.ps1` refactor, no manifest/hash/Steam build id, no Saves backup; duplicate the small helpers |
| S3 state sets: pawn holds a SET (manual states + map automatic flags), tags gated by membership, one transition path, panic overrides only the manual subset | KEPT (core) | Ask 4. No legacy CL-save conversion, no cross-save remap, simple prune on state delete |
| S4 Cold/Hot driver: per-map tracker, sample every 250 ticks, deadband (Cold on 5C / off 12C; Hot on 30C / off 24C), Cold and Hot exclusive, persisted | KEPT (core) | Ask 1/2. Hysteresis = deadband. Minimum-dwell timer, settings UI, caravan/off-map handling: deferred until a real flip-flop (owner can say if he wants dwell now) |
| S5 loadout authority: remove vanilla policy veto (4 warning paths + ValidApparelFor), scoped optimizer handling with IL anchor check, layer conflicts by row priority then rank, swap = replace or RemoveApparel | KEPT (core) | Ask 1/2. Keep the IL anchor test so a game update cannot silently break it. Pending-removal persistence, stockpile-full check, BPC/outfit-stand audit: deferred |
| S6 UI: Assign column shows "Acolyte + Cold" (automatic marked), manual-state checklist, condition popup lists manual + automatic states, remove vanilla Outfit column, keep forced-apparel clear | KEPT (core) | Ask 1/2/4. Mass add/remove, "why blocked" explanations, gizmo audit, sort/filter rework: deferred |
| S7 integrated session: small fixture (2-3 colonists, restrictive policy), V1 policy absent + parka worn, V2 Acolyte+Cold, ColdSnap, recovery, V3 multiple manual states, panic, save/reload; read the log | KEPT (lite) | Evidence. No CL baseline run (capability absent is the baseline) except V1 if the validator needs it; no 12-colonist fixture/DPI/screenshot sweep |
| Pure tests: TemperatureBand, Activation, PawnStates (incl. panic), persistence round trip, PolicyPatch IL anchors, light Package | KEPT | Fast gate |
| Docs: mod README/CLAUDE/STRUCTURE; parent STRUCTURE/DECISIONS/GOTCHAS/FEATURES/ROADMAP | KEPT (short) | RELEASING/TOOLS/TESTING/AGENTS/CHANGELOG, S8: deferred |
| S9 one-way CL import | IN SCOPE (owner 2026-12-16: "pull the CL loadout import (S9) into scope so my existing loadouts carry over") | Existing Acolyte/Soldier/Winter/Standard/Medicine tags and states must carry over; slice runs last, after S7 |
| Structural extractions (StateCatalog, PanicMode, ApparelSelection, ...) | DEFERRED, split on contact | Extract only where a file would pass ~800 lines (the overview file likely) |
| Minimum dwell, temp settings UI, caravan snapshots, prosthetic gating, unresolved-ref UI, duplicate-name rejection | DEFERRED | No real failure yet (prototype-first) |

UI direction (owner 2026-12-16 9:25 AM CT, "Good direction"): the S6 UI slice builds to the v2 mockups at docs/mockups/layered-loadouts-v2/index.html (one cohesive redesign, 38 pages, style guide; screens drawn from source are flagged unverified in its coverage table). S6 scope amended from "core UI" to follow these mockups; the lead may split S6 into sub-slices per screen group.

Slice order: S1 -> S2 -> S3 -> S4 -> S5 -> S6 -> S7 (S3+S4 can share a dev; one heavy job at a time; game launches only in S5 smoke and S7, lead owns launch/close).

Open owner questions (assumed answers in full draft Open questions): (1) working name "Layered Loadouts"; (2) include minimum-dwell now or wait for a real flip-flop (default: wait); (3) default thresholds Cold 5/12C, Hot 30/24C.

---
# Full draft (Astra, reference)

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "Go with option A: fork Compositable Loadouts into my own mod, with temperature as a separate condition and the vanilla policy removed or hidden. Plan it." (owner choice card, 2026-12-16) | S1–S7 | Run the independent fork on RimWorld 1.7. Assign Winter alongside High Archist, observe automatic Cold activation and verify the absence of competing vanilla policy controls and vetoes. | kept |
| 2 | "I think the mod is in the right direction but im still getting confused as to why the vanilla policy is still there and its missing the ability for pawns to take on/off winter clothes dependant on weather changes. im curious about forking the loadout mod for my own that makes sense for me." (owner, original ask) | S3–S7 | Reproduce Soldier, High Archist, Winter and Standard assignments using the owner's actual apparel definitions. Observe a cold snap, recovery, conflicting layers and a restrictive underlying policy. | kept |
| 3 | "I want a rimworld project folder setup like the other modding projects, and start with its first mod." (owner) | S1–S2, S8 | Build from the independent mod checkout against the installed game, verify the staged package, preview activation against the owner's actual mod list and complete a reversible approved deployment. | kept |
| 4 | "i imagine a pawn can have multiple states that it can be applied to it" (owner via Skippy 2026-12-16) | S3–S7, S9 | Recreate Nomi's Acolyte, Winter, Standard and Medicine rows from screenshot 5. Observe simultaneous Acolyte and Cold states, compatible gear from both tags, independent manual toggles, panic restoration and save/reload. If S9 ships, import her original Acolyte state into a singleton manual set. | kept |

## Goal

Fork Compositable Loadouts into **Layered Loadouts** (working name), an independently maintained RimWorld 1.7 mod in `mods/LayeredLoadouts/`. Give every pawn a set of simultaneously active manual and automatic states, let each applied tag test membership in that set, and make the loadout the single apparel decision the player manages.

Diagnosis: none (new functionality and intentional changes to upstream behavior).

## Placement

### Evidence and boundaries

| Concern | CL today — verified | Layered Loadouts — proposed |
|---|---|---|
| Pawn state | One `Loadout.currentState`, replaced by `SetState` | A set containing any number of manual states and applicable automatic states |
| Applied tag | Any, equals one state, or differs from one state | Any, contains one state, or excludes one state |
| State definitions | Global named labels | Global manual definitions plus built-in driver-owned definitions |
| Temperature | No state driver | Cold and Hot maintained from outdoor temperature with hysteresis and dwell |
| Panic | Replaces the current state, blocks `SetState`, restores `priorState` | Temporarily overrides manual membership while automatic membership continues |
| Evaluation | On-demand LINQ projections and scheduled job resolution | On-demand projections over the effective set, with explicit updates on relevant transitions |
| Apparel policy | Vanilla filter can veto loadout choices | Scoped loadout authority and a single Assign workflow |

- **Verified upstream source.** [Loadout.cs](https://raw.githubusercontent.com/simplyWiri/Loadout-Compositing/main/Source/Loadouts/Loadout.cs), [LoadoutElement.cs](https://raw.githubusercontent.com/simplyWiri/Loadout-Compositing/main/Source/Loadouts/LoadoutElement.cs) and [LoadoutManager.cs](https://raw.githubusercontent.com/simplyWiri/Loadout-Compositing/main/Source/Loadouts/LoadoutManager.cs) establish the single-state model, activation projections, panic transitions and configured-tag accounting. See also `docs/plans/loadout-mod-research.md`, “CL state model (verified).”
- **Verified upstream source.** The [think node](https://raw.githubusercontent.com/simplyWiri/Loadout-Compositing/main/Source/AI/ThinkNode_LoadoutRealisation.cs) checks eligibility and emergencies, resolves clothing before fetching other items, and normally retries after 10,000–15,000 ticks. Its unloading path excludes worn clothing.
- **Verified installed CL DLL in the draft inspection.** Policy reads occur in `ValidApparelFor`, `LoadoutComponent.AddTag`, `InsertElement`, `Tag.Add` and `MainTabWindow_LoadoutOverview.InfoFor`.
- **Verified installed vanilla DLL and XML in the draft inspection.** Assign's `Outfit` column exposes the policy manager and forced-apparel reset. `JobGiver_OptimizeApparel.TryGiveJob` checks policies for both worn and candidate apparel. `OutdoorTemp`, `Wear`, `RemoveApparel`, locked and forced checks, vacuum protection and ordinary removal-and-haul behavior exist.
- **Verified owner data.** `Autosave-3.rws` contains seven tags and five states. Nomi has `LoadoutState-0` (Acolyte), a positive Acolyte condition, then Winter, Standard and Medicine at Any. Acolyte contains a cape, ruffle shirt and ladies hat. Winter contains a parka, fleece shirt and gloves. The cape and parka compete for the outer layer.
- **Verified environment.** RimWorld `1.7.5028 rev893`, Waylith, .NET 10 runtime. The draft inspection found Harmony first, CL last, only SDK `8.0.427`, and a running game. Recheck these before implementation.
- **Source discrepancy.** The available [upstream project](https://raw.githubusercontent.com/simplyWiri/Loadout-Compositing/main/Source/Inventory.csproj) targets 1.6/net472. Installed 1.7 uses .NET 10, Harmony 3, `Assembly-CSharp` and `UnityStubs`. Equal binary sizes in the research establish neither source parity nor a reproducible 1.7 build.
- **Superseded research recommendation.** The research's add-on and separate element-temperature alternatives predate the owner's multi-state correction. Retain its verified observations as evidence.
- **Proposed design.** The following persistence format, thresholds, patch boundaries and UI behavior require implementation and verification. No build or game test was performed during planning.

### Parent repository — `~\projects\rimworld`

Keep `mods/` ignored. The mod owns its Git history. No parent submodule or committed mod source.

| Path | Responsibility |
|---|---|
| `scripts/mods/build.ps1` | Resolve game and Workshop paths and invoke the selected mod's standalone build. |
| `scripts/mods/deploy.ps1` | Install, activate and undo a local mod independently of historical removal operations. |
| `scripts/mods/prepare.ps1` | Extract process checks, config loading and verified backup functions from `apply.ps1`. |
| `scripts/mods/apply.ps1` | Consume shared safeguards while preserving its existing approved removal workflow and CLI. |
| `scripts/mods/test.ps1` | Exercise deployment transformations and rollback against isolated copies of real inputs. |
| `CLAUDE.md`, `STRUCTURE.md`, `README.md`, `docs/{ARCHITECTURE,DECISIONS,FEATURES,GOTCHAS,ROADMAP}.md` | Record the first mod, repository boundary and newly authorized write operations. |
| `docs/plans/loadout-fork.md` | This replacement plan, placed by the orchestrator. |

### Independent mod repository — `mods/LayeredLoadouts/`

Keep the upstream `Source/` organization where responsibilities remain coherent. Paths below are relative to the mod root.

**Package and tooling**

| Path | Responsibility |
|---|---|
| `LICENSE`, `COPYING`, `NOTICE.md`, `CHANGELOG.md` | LGPL and GPL texts, upstream attribution and dated modification record. |
| `.gitignore`, `.gitattributes`, `global.json` | Generated-artifact exclusions, text conventions and compatible SDK selection. |
| `LayeredLoadouts.sln`, `Source/LayeredLoadouts.csproj` | Replace inherited solution and project names and obsolete build configuration. |
| `About/About.xml`, `LoadFolders.xml` | Fork identity, dependencies, incompatibilities and 1.7-only content selection. |
| `Defs/{BillMode,JobDef,KeyBindingDef,PawnColumnWorkers,ThinkTreeDefs}.xml` | Rename owned definitions and associated class references. |
| `1.7/Defs/{KeyBindingDefs_Overview,MainButtonDefs}.xml` | Retain the installed overview and shortcut. |
| `Patches/PawnTables.xml` | Insert the fork's Assign column. Leave conditional vanilla-column removal to runtime. |
| `Textures/LayeredLoadouts/`, `Source/Utility/Textures.cs` | Prefix fork-owned texture paths. |
| `Languages/English/Keyed/{English,States,Temperature}.xml` | Fork translation keys, state ownership, conditions, settings and explanations. |
| `scripts/build/build.ps1`, `scripts/lib/owner-run.ps1` | Standalone build, stage verification, Grounded-style logging and native exit handling. |
| `scripts/test/smoke.ps1` | Isolated profile checks, controlled launch, log collection and shutdown. |
| `README.md`, `CLAUDE.md`, `AGENTS.md`, `STRUCTURE.md`, `RELEASING.md`, `docs/{ARCHITECTURE,DECISIONS,FEATURES,GOTCHAS,TOOLS,TESTING}.md` | Standalone development, maintenance, acceptance and release documentation. |

**State model and automation — paths under `Source/`**

| Path | Responsibility |
|---|---|
| `ModBase.cs`, `Settings.cs` | Registration and settings persistence. Delegate temperature presentation and validation. |
| `Loadouts/LoadoutState.cs`, `Loadouts/LoadoutManager.cs` | State identity and global definitions, existing tag and bill links. |
| `States/StateCatalog.cs` | Extract state registration, stable identity, built-ins, rename and deletion rules from the manager. |
| `States/PawnStates.cs` | Pawn manual membership, automatic membership, panic override and read-only effective set. |
| `States/StatePersistence.cs` | Versioned Scribe representation, legacy singleton conversion and reference reconciliation. |
| `States/PanicMode.cs` | Extract panic entry, exit, participant tracking and restoration from manager and loadout. |
| `Loadouts/LoadoutElement.cs` | Retain one optional state reference and polarity. Test membership against the supplied set. |
| `Loadouts/Loadout.cs` | Ordered assignments and on-demand live or hypothetical projections. |
| `Loadouts/LoadoutActivation.cs` | Extract transition comparison, inactive-item accounting and update requests from `SetState`. |
| `Loadouts/LoadoutComponent.cs` | Pawn lifecycle, persistence delegation and assignment mutations. |
| `Temperature/TemperatureBand.cs` | Pure Cold and Hot entry, exit and dwell calculations. |
| `Temperature/MapTemperatureTracker.cs` | MapComponent sampling, committed automatic state persistence and pawn synchronization. |
| `Temperature/TemperatureSettings.cs` | Per-state defaults, validation and Celsius conversion boundaries. |
| `Tags/Tag.cs`, `Tags/ItemPreset.cs` | Stable default conditions, duplication, owned identifiers and removal of policy warnings. |

**Apparel and integrations — paths under `Source/`**

| Path | Responsibility |
|---|---|
| `AI/ThinkNode_LoadoutRealisation.cs` | Retain job ordering and emergency guards. Extract clothing decisions. |
| `Apparel/ApparelSelection.cs` | Candidate discovery, row priority, alternatives, scoring and reachability. |
| `Apparel/ApparelEligibility.cs` | Shared wear, displacement, forced, locked and environmental safety checks. |
| `Apparel/ApparelRemoval.cs` | Identify previously desired garments that may safely be removed without replacement. |
| `Apparel/ApparelAuthority.cs` | Eligibility boundary and successful optimizer-integration status. |
| `Patches/OptimizeApparel_TryGiveJob_Patch.cs` | Replace inherited policy/drop transpiler with scoped optimizer integration. |
| `Patches/OptimizeApparel_ApparelScoreGain_Patch.cs` | Reconcile the `ApparelScoreRaw` patch with scoped authority and remove the global restriction. |
| `Patches/{FirstUnloadableThing_Patch,DropUnusedInventory_Patch}.cs`, `Loadouts/GearAssignment.cs` | Preserve configured versus active item accounting under state changes. |
| `Utility/{Utility,BetterPawnControl}.cs`, `Patches/{BetterPawnControl_EmergencyToggle_Patch,Pawn_SetFaction_Patch}.cs` | State accessors, panic integration and defaults when joining. |

**UI — paths under `Source/`**

| Path | Responsibility |
|---|---|
| `GUI/Dialog_LoadoutEditor.cs`, `GUI/AppliedTagRow.cs` | Extract applied-row drawing and retain one condition control per assignment. |
| `GUI/Dialog_SetTagLoadoutState.cs` | Shared Any, Active and Inactive picker for manual and automatic definitions. |
| `GUI/Dialog_LoadoutStateEditor.cs` | Manual state management, automatic-state descriptions and panic-state selection. |
| `GUI/PawnColumnWorker_LoadoutState.cs`, `GUI/StateSetPicker.cs` | Multi-state summary, individual toggles and mass add/remove operations. |
| `GUI/StatePreview.cs` | Live or hypothetical state sets shared by editor, overview, stats and coverage. |
| `GUI/AssignApparelControls.cs`, `GUI/ForcedApparelControl.cs` | Conditional removal of the vanilla Assign column and replacement forced controls. |
| `GUI/Dialog_TagEditor.cs`, `GUI/TagAssignmentPanel.cs`, `GUI/TagItemList.cs` | Extract defaults, mass assignment and item-list rendering from the large editor. |
| `GUI/MainTabWindow_LoadoutOverview.cs`, `GUI/OverviewTagChip.cs` | Extract chip layout, state labels, activation styling and explanations. |
| `GUI/{Panel_PawnStats,Panel_GearTab,Panel_ShowCoverage,PawnColumnWorker_TagSummary,Alert_PanicModeActive}.cs`, `Utility/ApparelUtility.cs` | Consume shared state and priority projections throughout existing views. |
| `GUI/TemperatureSettingsPanel.cs`, `Utility/Strings.cs` | Localized threshold editing, reset and explanatory text. |
| `GUI/LoadoutCopyPaste.cs`, `GUI/Panel_InterGameSettingsPanel.cs` | Assignment-condition preservation and cross-save state remapping. |

Apply the mechanical namespace rename across inherited `Source/**/*.cs`, including `Inv*DefOf` types, bill patches, job drivers, overview workers and hotkey lookups. Confirm exact containing files for `CopiedTags`, `ApparelCoverage`, `BodyPartCoverage` and integration classes against the pinned checkout. Available upstream snapshots differ.

**Size rule.** Inventory file lengths before editing. Keep changed code files below approximately 800 lines. Extract the overview's chips before extending its existing roughly 716 lines. Split oversized inherited editors by responsibility before adding controls.

The additional extraction and identity changes increase the initial upstream merge cost. They keep state ownership, temperature decisions, equipment selection and rendering independently testable.

## Sequence

### S1 — essential — Establish the independent fork

1. Recheck the draft's `dk-2f86d413` and `dk-3d988cc2` using filtered `dk list --json` and `dk show --json`. Planning's Docket reads returned `DOCKET_NOT_A_REPO` despite Git recognizing the checkout. Resolve that tooling issue before item writes. Follow `docket guide`, claim in the implementation worktree and release on completion.
2. Clone [simplyWiri/Loadout-Compositing](https://github.com/simplyWiri/Loadout-Compositing) with history into `mods/LayeredLoadouts/`. Rename the remote to `upstream`, establish local `main` and record the upstream SHA. Add an owner-controlled `origin` only when authorized.
3. Compare the pinned tree, 1.7 definitions and assembly references with Workshop item `2679126859`. Record the verified `Inventory.dll` SHA-256 `AD2F875D830F371B434D92D59026E390C00882AFD88498F6721C8B3CA9F61FB1`.
4. Locate the 1.7 build configuration in upstream history or reconstruct it against the installed API. Establish a compiling, behavior-preserving baseline. Record missing source and differences from the Workshop package.
5. Remove inherited compiled outputs, obsolete version packages and `About/PublishedFileId.txt` from the fork's tracked working tree. Ignore generated archives, `bin/`, `obj/`, `dist/`, `.tmp/`, logs and external DLLs.
6. Adopt display name `Layered Loadouts`, package ID `dirtyredz.layeredloadouts`, Harmony ID `dirtyredz.layeredloadouts.harmony`, namespace and assembly `LayeredLoadouts`, owned Def prefix `LL_` and translation prefix `LayeredLoadouts.`.
7. Rename `W_PerTag`, `CL_*`, related DefOf fields, class names, lookups, Scribe IDs and the pawn's deep `loadout` key. Prevent accidental CL serialization collisions.
8. Declare `Wiri.compositableloadouts` incompatible. Retain Harmony dependency/order and existing Combat Extended, Awesome Inventory Forked and Space Base Decorative incompatibilities. Detect simultaneous activation and stop fork initialization with one actionable error.
9. Preserve `LICENSE`, existing notices and Wiri, DrowsyCorgi/NotooShabby and Madman666 credits. Record changed paths, dates, upstream SHA and maintainer in `NOTICE.md` and the changelog.
10. Retain LGPL-3.0 for the fork. Ship both license texts and equivalent access to matching source, build scripts and instructions alongside any binary release. Verify texture redistribution rights before publication. See [LGPL v3](https://opensource.org/license/lgpl-3-0) and [GPL v3 §§5–6](https://opensource.org/license/gpl-3.0).
11. Fetch upstream periodically, review changes since the recorded SHA and cherry-pick applicable source fixes with attribution. Reconcile identifiers manually and rebuild locally.

**Save boundary.** No direct CL save compatibility in v1. Preserve CL saves, settings and subscriptions. Use a fork-native save and recreate assignments unless optional S9 is selected. Switching the active mod list alone cannot migrate serialized managers, jobs, bills and cross-references.

Validation: none (repository foundation and source reconciliation).

### S2 — essential — Reproducible build, deployment and rollback

1. Check `Get-Command dotnet` and `dotnet --list-sdks`. Require a compatible .NET 10 SDK. If missing, report the [SDK download](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) and recheck instructions. Do not silently install software.
2. Target `net10.0`, Release, using explicit non-copying references to game-root `Assembly-CSharp.dll`, `UnityStubs.dll`, required Waylith assemblies and Workshop `2009463077\1.7\Assemblies\0Harmony.dll`.
3. Retain build-time publicization only for required internals. Pin compatible tooling, validate Harmony 3 signatures and pass the assembly explicitly during patch registration. Follow the [1.7 migration notes](https://rimworldwiki.com/wiki/Modding_Tutorials/RimWorld_1.7_Mod_Updates).
4. Stage a clean `dist/LayeredLoadouts/` with shared content, 1.7 definitions and exactly one fork DLL in `1.7/Assemblies/`. Preserve shared-root plus version-folder loading.
5. Read back XML, DLL identity, version, package contents and hashes. Write a manifest outside the package containing game version, Steam build ID, dependency hashes and Git SHA.
6. Mirror Grounded's PowerShell 5.1, ASCII, `$PSScriptRoot`, timestamped logs, explicit native exit codes and final `OK`/`FAILED` convention. Every entry point accepts `-DryRun` with zero writes, including logs.
7. Extract shared safeguards from `apply.ps1`. Preserve its existing workflow. Move its current unconditional log and directory creation behind the execution guard.
8. Deploy a verified copy into `RimWorld\Mods\LayeredLoadouts`. Copy deployment adds a step and isolates the installed game from incomplete working builds.
9. Refuse deployment while `RimWorld*` runs, on build mismatch, missing dependencies or unknown destination contents. Require owner approval for real installation and configuration changes.
10. Back up Saves, `ModsConfig.xml` and any prior managed installation under `.tmp/backups/<stamp>/`. Verify counts, sizes and configuration hash before writes.
11. With explicit `-Activate`, replace CL's active entry in place case-insensitively, or append the fork after dependencies when CL is absent. Reject duplicate or simultaneous CL/fork entries. Preserve unrelated IDs and ordering.
12. Validate and atomically replace config through a temporary file. Restore prior config and package on failure. `-Undo` uses the recorded backup and refuses to overwrite unrelated subsequent changes. Save restoration remains separately authorized.
13. Never edit Workshop content, change subscriptions or invoke the historical removal workflow during activation.

Validation: none (tooling covered by package read-back and isolated deployment tests).

### S3 — essential — Replace the single state with pawn state sets

**S3a — essential — Identity and persistence**

1. Give every state an immutable ID and an ownership kind, Manual or Automatic. Preserve manual identities across rename. Reserve stable built-in identities for Cold and Hot. Replace CL's name-based equality with identity-based equality and hashing.
2. Keep definitions global within the save. Separate state and tag namespaces. A tag named Winter has no implicit behavior. Reject ambiguous duplicate state display names and require an explicit rename when importing a conflicting manual name.
3. Store manual membership independently on each pawn. The driver owns automatic membership. Expose the effective `activeStates` as a read-only set derived from manual membership, any panic override and committed automatic membership.
4. Version the fork's Scribe payload. Persist manual state references in deterministic order, panic participation and ordinary loadout data. Persist authoritative automatic state and transition ticks on each map. Retain a pawn's last-known automatic snapshot for off-map display and reconcile on spawn/load.
5. Support legacy singleton fields within the fork's own serialization boundary. A valid `currentState` becomes a singleton manual set, null becomes empty. During legacy panic, recover the saved manual state from `priorState` and restore the override separately. Never mistake ID zero for null.
6. Resolve references after definitions load, deduplicate membership and register built-ins exactly once. Report unresolved references. Keep affected assignments visibly unresolved and inactive until repaired. Never silently turn a missing conditional reference into Any.
7. Update tag default persistence from name-only matching to stable references. Resolve legacy names only when unambiguous. Cross-save sharing requires explicit manual-state remapping and built-in identity matching.

**S3b — essential — Activation and existing callers**

1. Retain one optional state reference and one Active/Inactive polarity on each applied `LoadoutElement`.

   | Condition | Activation |
   |---|---|
   | Any | Always active |
   | State X is Active | X belongs to the effective set |
   | State X is Inactive | X is absent from the effective set |

2. Preserve screenshot 5's single popup. Acolyte can require Acolyte, Winter can require Cold, and Standard and Medicine can remain Any. Both conditional rows activate independently when the pawn has both states.
3. Defer multi-clause AND expressions. The requested composition works through separate rows. An AND editor would introduce additional serialization, contradictory-condition handling, deletion rules and preview complexity. The deliberate limitation is that one row cannot require both Acolyte and Cold.
4. Replace single-state getters/setters with explicit manual add/remove, batch manual changes and driver-owned synchronization. Replace `CurrentState` and scalar arguments in `ElementsWith`, `TagsWith`, `ItemsWith`, `CarriedItemsWith`, `HypotheticalWornApparel`, `HypotheticalProsthetics` and their callers with effective or preview sets.
5. Introduce one transition path that captures the previous active assignments, applies one mutation batch and compares the resulting assignments. Include condition edits, additions, removals, reordering and shared-tag changes. Compare both additions and removals.
6. Queue newly inactive non-apparel items once, respecting overlapping active requirements through existing assignment accounting. Preserve `AllTags`, `AllElements` and configured-tag production counts. Audit `Desires`, `ItemsAccepting`, `AssignGear`, inventory unloading and rank scoring.
7. Keep state projections on demand. Avoid per-tick scans and a second authoritative active-tag cache. Notify UI on membership changes even when no assignment changed. Request work only for a meaningful desired-item or priority change.
8. An automatic condition applies to its whole assignment, including ordinary carried items. Reject automatic gating for tags containing prosthetics in both polarities, including subsequent edits to shared tags and defaults. Explain the restriction. Preserve manual surgery approval and declined-prosthetic tracking.
9. Preserve assignment conditions through `Equivalent`, duplication, copy/paste, drag/drop, defaults and mass assignment. Copying assignments leaves the destination pawn's membership untouched.

**S3c — essential — Panic and state lifecycle**

1. Treat panic as a temporary replacement of the effective manual subset with the selected manual panic state. Keep the underlying manual set intact. Continue combining the current automatic subset throughout panic.
2. Preserve CL's current-map activation scope, hotkey, alert and Better Pawn Control entry point. Track participating pawns explicitly so exiting panic restores them even after map transfers or reloads.
3. Block ordinary manual toggles for participating pawns during panic. Allow driver changes through their own API. Restore all original manual memberships against the latest automatic set on exit.
4. Replace CL's one-sided panic tag comparison with the shared transition calculation. Preserve intentional emergency interruption behavior only on explicit panic entry. Automatic transitions never use that interruption path.
5. On manual-state deletion, show affected memberships, assignment conditions, defaults and panic references. Require confirmation before resetting affected conditions to Any. Prune the deleted ID everywhere, including caravans and previews, without disturbing other memberships. Restore participants before deleting an active panic definition.
6. Automatic definitions cannot be renamed, deleted, selected for panic or mutated by manual integrations.

Validation: V2 and V3.

### S4 — essential — Drive Cold and Hot without oscillation

1. Use one `MapTemperatureTracker` per map. Sample `map.mapTemperature.OutdoorTemp` every **250 game ticks**. Use the pawn's current map, independent of room temperature, forecast or seasonal averages.
2. Provide separately editable entry, exit and minimum-dwell settings for each built-in state. Store temperatures in Celsius and durations in game ticks. Display and accept the game's selected temperature units.

   | Automatic state | Enter | Exit | Default minimum dwell |
   |---|---|---|---|
   | Cold | ≤ 5°C / 41°F | ≥ 12°C / 53.6°F | 2,500 ticks, one game hour |
   | Hot | ≥ 30°C / 86°F | ≤ 24°C / 75.2°F | 2,500 ticks, one game hour |

3. Require finite values, valid dwell durations and ordered thresholds `Cold enter < Cold exit < Hot exit < Hot enter`. Provide localized validation and reset. These defaults are proposed settings.
4. Initialize from the first valid sample, leaving a state inactive inside its deadband when no history exists. Retain committed membership between entry and exit. Require the dwell interval since the last committed change before reversing it.
5. Evaluate both states from one sample and commit the result atomically. Prevent simultaneous Cold and Hot. If a direct extreme-to-extreme switch is blocked by dwell, retain the previous commitment until an eligible sample. Reevaluate current temperature when dwell expires.
6. Persist each map's committed flags and last transition ticks. Settings changes take effect at the next sample and respect existing dwell. Reloading or editing settings must not reset the timers.
7. Propagate changes to affected pawns as one automatic-membership update each. Call `RequiresUpdate()` once when effective assignments change, even when immediate manual resolution is disabled. Preserve the ordinary bounded retry when no job is available.
8. Synchronize new holders, spawn, map transfer and load against the destination map's committed flags. Newly added assignments evaluate against the current set immediately. Avoid repeated outdoor readings per pawn.
9. Suspend automatic clothing work for unspawned pawns and caravans. Display their last-known automatic membership as suspended until map entry. Keep manual editing available where CL supports it.
10. Cold snaps and heat waves affect these states through measured outdoor temperature. Leave independent rain, snow and calendar-season drivers as optional future work using the same ownership rules.

Validation: V2 and V3.

### S5 — essential — Make the loadout authoritative and complete clothing swaps

**S5a — essential — Remove the competing policy decision**

1. Retain `pawn.outfits`, `CurrentApparelPolicy`, policy serialization and the forced handler for vanilla and external readers. Avoid rewriting shared policies or globally patching `ThingFilter.Allows`.
2. Define authority around eligible spawned player loadout holders. Preserve upstream exclusions for noncolonists, quest lodgers and locked-apparel cases. Keep ordinary vanilla behavior outside this scope.
3. For eligible pawns without configured apparel, allow ordinary optimization without a hidden policy restriction. Once apparel is configured, use the fork's selection even when every conditional apparel row is inactive.
4. Remove the hard policy veto from `ValidApparelFor` and all four warning paths. Retire `onlyItemsFromLoadout` and its global negative-score behavior.
5. Replace the inherited optimizer transpiler with scoped handling of both verified policy branches. Preserve recoloring, forced and locked controls, environmental safeguards and ordinary behavior for excluded pawns.
6. Verify patch anchors and signatures against the installed assembly. Enable authority and column removal together only after successful verification. On unsupported method shape, retain visible policy controls and report one actionable compatibility error.

**S5b — essential — Resolve competing and newly inactive garments**

1. Preserve gender, body-part, wearability, forbidden, burning, biocode, reservation, reachability, apparel-source and emergency checks. Apply the same protections to rank upgrades and displacement.
2. Resolve incompatible layers by applied-row priority, then alternative rank, then existing quality and warmth scoring. State type confers no priority. A compatible lower-row item remains eligible.
3. Use vanilla `Wear` for replacements. Permit an explicit higher-priority assignment to win when seasonal scoring alone would retain a lower-priority garment.
4. Track which worn garments were accepted exclusively by newly inactive assignments. Recheck against every remaining active item before removal. Protect unrelated clothing and equipment.
5. Prefer an eligible replacement. Otherwise allow standalone `RemoveApparel` with ordinary hauling to storage, including when candidate discovery returns an empty list. Preserve pending removal intent across reload and discard it if the garment becomes desired again.
6. Keep removed clothing available for reuse. Avoid wardrobe inventory and custom hauling queues. Verify safe behavior with a full stockpile.
7. Issue one job per decision and recheck eligibility before displacement. Preserve bounded retry, emergency guards, drafted pawns and player orders. Avoid recurring wear/remove cycles.
8. Preserve ideology, royalty and vacuum protections. Explain unsatisfied or conflicting requirements. Audit Better Pawn Control, alternative inventory interfaces, outfit stands and competing optimizer patches. Record verified integrations and conflicts separately.

Validation: V1–V3.

### S6 — essential — Show multiple states and explain each tag

**S6a — essential — Assign and state management**

1. Retain Current loadout, Edit and Edit Loadout States. Display multiple active labels in one column, such as **Acolyte + Cold**. Distinguish automatic membership visually and textually. Use compact overflow with a complete tooltip on narrow layouts.
2. Open a checklist for independent manual toggles. Provide explicit mass Add, Remove and Clear manual states operations for existing map/caravan scopes. Preserve other memberships. Show automatic entries read-only.
3. In Loadout States, group editable manual definitions and built-in automatic definitions. Show Cold and Hot ownership, current thresholds, dwell and a settings shortcut. Restrict panic selection to manual states.
4. When optimizer integration succeeds, remove `Outfit` and one redundant adjacent `GapTiny` from Assign. Preserve MedicalCare, FoodRestriction, DrugPolicy and the shared outfit-column definition.
5. Removing the column removes its Manage apparel policies header. Move forced-apparel indication and Clear forced beside loadout controls, retaining multi-pawn behavior.
6. Inspect remaining apparel-policy entry points in-game. Hide confirmed policy-management gizmos for managed pawns only. Keep Gear inspection, forced controls and third-party interfaces intact.

**S6b — essential — Applied tags, overview and previews**

1. Preserve screenshot 5's popup, **Active when [Acolyte] is [Active]**. Its dropdown includes manual and automatic definitions. Selecting Cold for Winter uses exactly the same predicate and control as selecting Acolyte for Acolyte.
2. Display Any, positive and negative conditions clearly. Explain inactive assignments using current membership, outdoor temperature, thresholds and remaining dwell where relevant.
3. Show why Soldier's flak jacket prevents Winter's parka and how moving Winter higher changes the result. Explain compatible gloves and shirts independently.
4. Replace the scalar preview with Live or an explicit hypothetical set. Allow simulated manual and automatic membership in preview only. Distinguish an explicitly empty preview from Live. Use the same projection for stats, apparel, coverage, prosthetics and overview.
5. Update overview state sorting, painting, filters, cache keys, chip widths and inactive styling. Include membership, condition and assignment revisions in invalidation. Pass the owning pawn through condition edits and reorder operations.
6. Preserve ranked alternatives, coverage grid, drag/drop, copy/paste, mass assignment and defaults from screenshots 2–4. Preview operations must never change live membership, persist automatic overrides or schedule jobs.

**UX benchmark**

Keep Awesome Inventory's gear-first organization and CL's ordered visual tags. Borrow Outfitted's understandable temperature controls and readable thresholds.

The everyday interaction is adding Winter, selecting Cold in its existing condition popup and leaving Acolyte selected. The player can see both active states and which garments each contributes.

Validation: V1–V3.

### S7 — essential — Integrated game acceptance

1. Prepare the isolated fixture and smoke procedure below. Freeze its inputs before independent baseline measurement.
2. Combine identity, state composition, temperature, panic, UI, policy, priority, safety and reload checks in one integrated candidate session.
3. Capture all five reference views, transition evidence and the corresponding game log. Resolve failures before approving deployment.

Validation: V1–V3.

### S8 — essential — Document maintenance and release

Complete both repositories' living docs and release checklist. Verify package contents, licenses, matching source availability and reproducibility. Tag only after acceptance. Publication and pushing remain separate deliberate operations.

Validation: none (documentation and release procedure).

### S9 — optional — One-way CL import

1. Add `Source/Import/ClTagReader.cs` for read-only CL save parsing, `Source/Import/ClTagMapper.cs` for identity and condition translation, and `Source/GUI/Dialog_ImportClTags.cs` for preview, conflict resolution and explicit pawn mapping.
2. Read an explicitly selected copy of a supported CL save. Import tag definitions, alternatives, quantities, filters and named states into a fork-native save with fresh IDs. Preserve source-to-destination mappings.
3. Offer opt-in mapping of selected source pawns to explicitly selected destination pawns. Preview ordered assignments and membership changes. Never infer a pawn match solely from a name.
4. Convert each valid CL `currentState` to a one-element manual set and null to an empty set. For an active CL panic override, recover the ordinary manual state from `priorState`. Preserve positive, negative and Any assignment predicates. Resolve legacy `switchValue` when present.
5. Recognize Scribe's omitted default numeric ID zero, including Nomi's `LoadoutState-0`. Import a manually named Cold or Hot as a conflicting manual definition requiring rename. Leave automatic membership entirely to the destination map driver.
6. Report unsupported data, missing Defs and unresolved references before committing. Exclude active jobs, panic participation, surgery and bill references. Never load CL's assembly or modify the source save.

Validation: V4 if selected.

## Tests

Create `Tests/LayeredLoadouts.Tests.csproj` alongside `Source/`. Keep pure decision tests runnable without launching RimWorld. Use installed assembly metadata, real package contents and actual save copies for integration checks.

| Test file | Coverage |
|---|---|
| `Tests/PawnStatesTests.cs` | Empty, singleton and multiple manual memberships, automatic union, duplicate additions, independent removal, immutable IDs, rename and driver ownership. |
| `Tests/LoadoutActivationTests.cs` | Any/Active/Inactive truth table across simultaneous memberships, independent applied conditions, removal-only transitions, shared matches, unchanged sets and single update requests. |
| `Tests/StatePersistenceTests.cs` | Legacy singleton/null/zero conversion, panic migration, duplicate and unresolved references, built-in registration, deterministic round trip and off-map reconciliation. |
| `Tests/PanicModeTests.cs` | Multiple original manual states, automatic changes during panic, repeated entry/exit, reload, transfers, deletion and Better Pawn Control transitions. |
| `Tests/TemperatureBandTests.cs` | Exact Cold and Hot boundaries, first sample, deadband reversals, dwell expiry, extreme jumps, mutual exclusion, unit conversion, settings changes and invalid inputs. |
| `Tests/MapTemperatureTrackerTests.cs` | Independent maps, sampling cadence, spawn, transfer, caravan suspension, save/reload and notification counts. |
| `Tests/AssignmentPersistenceTests.cs` | Defaults, equivalence, copy/paste, mass assignment, creation, deletion, reorder, cross-save remapping and prosthetic gating restrictions. |
| `Tests/StatePreviewTests.cs` | Live versus explicit empty preview, multiple hypothetical states, overview invalidation and absence of live mutation or job requests. |
| `Tests/ApparelSelectionTests.cs` | Priority, alternative ranks, shared matches, inaccessible candidates, protected displacement and below-threshold vanilla scores. |
| `Tests/ApparelRemovalTests.cs` | Warm-up with and without alternatives, empty candidate list, pending removal reconciliation, forced apparel, unavailable storage and repeated decisions. |
| `Tests/PolicyPatchTests.cs` | Actual 1.7 optimizer IL at both policy sites, retained safety/recolor paths, unsupported-shape fallback and conditional column removal. |
| `Tests/PackageTests.cs` | XML class references, DefOf fields, translation keys, dependencies, owned identifiers and absence of bundled game DLLs. |
| `scripts/mods/test.ps1` | Dry-run immutability, backup verification, activation order, duplicate IDs, dependency refusal, rollback and undo using copied owner configuration. |
| `Tests/ClImportTests.cs` | Optional read-only import of actual CL data, singleton and null mapping, ID zero, polarity, order, filters, unresolved references and original-file integrity. |

Include negative cases for locked apparel, excluded pawns, missing prosthetic definitions, automatic-state mutation attempts and weather changes during panic. Confirm actual Scribe behavior in-game.

## Verification

### Commands

Run from the parent repository. These are proposed command contracts for the new scripts.

| Command | Required result |
|---|---|
| `dotnet --list-sdks` | Compatible .NET 10 SDK available. |
| `powershell -NoProfile -File scripts\mods\build.ps1 -Mod LayeredLoadouts -DryRun` | Report prerequisites, locations and selected assemblies without writes. |
| `powershell -NoProfile -File scripts\mods\build.ps1 -Mod LayeredLoadouts` | Restore, Release build, stage verification and manifest succeed. |
| `dotnet test mods\LayeredLoadouts\Tests\LayeredLoadouts.Tests.csproj -c Release` | All applicable tests pass. |
| `powershell -NoProfile -File scripts\mods\test.ps1` | Isolated deployment, activation and rollback checks pass. |
| `powershell -NoProfile -File scripts\mods\deploy.ps1 -Mod LayeredLoadouts -Activate -DryRun` | Show the exact destination and CL-to-fork configuration change. |
| `powershell -NoProfile -File mods\LayeredLoadouts\scripts\test\smoke.ps1 -DryRun` | Verify isolation and show launch and cleanup steps. |
| `dk check` | Parent Docket integrity passes before pushing. |

After owner approval and with the game closed, repeat deployment without `-DryRun`. Verify installed hashes and active ordering. Exercise `-Undo` against the isolated destination before relying on it for the live installation.

### Game fixture and launch budget

- Use build-host, RimWorld `1.7.5028 rev893`, the installed DLC set and the owner's active mod ordering, substituting only CL or the fork as appropriate.
- Prepare an approved disposable game copy and independent profile using the documented [`-savedatafolder`](https://rimworldwiki.com/wiki/Modding_Tutorials/Testing_mods) argument. Confirm isolation before loading a colony.
- Freeze an immutable 1.7 save containing neither loadout mod, approximately twelve colonists as in screenshot 1, a temperate surface map, ordinary storage, accessible apparel and a deliberately restrictive policy. Record SHA-256, map, pawn identities, starting tick and garment inventory.
- Reproduce the owner's actual Acolyte, Soldier, High Archist, Winter, Standard and Medicine definitions and relevant ordering. Include a compatible adult female colonist for the Acolyte hat, spare garments, and a second pawn for the no-replacement case.
- Record reproducible fixture checkpoints for real ColdSnap and HeatWave crossings. Include a recovery crossing during the dwell interval and a deadband observation. Keep fixture saves, manifests and screenshots outside version control.
- The lead checks for `RimWorld*`, launches the isolated game interactively, confirms the profile and loads the fixture. Use dev mode's real Add game condition and End/Remove game condition actions.
- Quit through the game menu and confirm process exit. Never kill the owner's game or modify live configuration while it runs. Preserve failure evidence.
- **Launch budget.** S1–S6 require no individual launches. Use one shared official-CL baseline session and one integrated fork session for the deterministic checks, saving and reloading within each session. Repeat the before/after pair only as required by independent validation.

### Logs and owner inspection

Use Waylith's actual `Logs/Player.log` and rotated `Player-prev.log`. Confirm timestamps and process IDs because startup logging may precede profile redirection.

- Require one `[LayeredLoadouts] initialized` line with fork version, game version and Harmony ID.
- In dev mode, log committed automatic transitions, map, temperature, tick, affected pawn count, effective assignment changes and clothing decisions. Avoid logging each sample.
- Check for unresolved types, missing Defs, duplicate keys, failed Harmony targets, missing translations, Scribe errors, recurring wear/remove jobs and new exceptions.
- The owner should inspect Assign, Loadout States, screenshot 5's condition popup, alternatives and coverage at ordinary and narrow/high-DPI layouts. Confirm simultaneous states are readable, automatic ownership is obvious and the priority explanation is understandable.

## Validation

The independent `validator` described in `agents/validator.md` measures these outcomes. The orchestrator records the baseline before developer dispatch using the pre-change parent SHA and pinned Workshop CL binary. Record parent and independent fork SHAs for the candidate.

Use the same frozen fixture, condition checkpoints, package hashes and game build on both sides. The lead prepares disposable packages. The validator makes no live installation changes. In compare mode, run before then after with one heavy process at a time. Report INCONCLUSIVE if isolation, required real conditions or observations cannot be established.

### V1 — Single apparel authority

- **Claim:** A restrictive vanilla apparel policy neither appears as a competing Assign control nor prevents a valid loadout choice.
- **Metric:** Policy column/header presence, policy-conflict warnings, requested garment worn and retained, forced-control availability.
- **Method:** Load the frozen fixture. Select the colonist whose underlying policy disallows parkas. Assign an unconditional parka-only tag with a reachable matching parka. Request satisfaction and allow 20,000 game ticks of ordinary activity. Inspect Assign, Gear, forced controls and overview. Repeat the same assignment on both packages.
- **Runs:** 1 deterministic pass/fail reproduction per SHA.
- **Target:** Zero competing policy controls in Assign, zero policy-conflict warnings, parka worn and retained, forced-apparel reset functional and underlying policy unchanged.
- **Baseline:** pending

### V2 — Simultaneous Acolyte and Cold states

- **Claim:** A pawn retains its manual role, adds winter clothing automatically in the cold and removes it after recovery without oscillation.
- **Metric:** Outdoor temperature in °C, game tick, visible manual and automatic memberships, active rows, committed transition count and actual worn garments.
- **Method:** Recreate Nomi's Acolyte, Winter, Standard and Medicine assignments. Use a compatible adult female colonist with an unrestricted policy. Put Winter above Acolyte for this check so the parka can displace the cape. Gate Acolyte on Acolyte Active and Winter on Cold Active. Leave Standard and Medicine at Any. On CL record the missing automatic-state capability and retain Winter at Any.
- **Method:** Begin above 12°C with Acolyte selected. Observe the warm outfit. Add a real ColdSnap and observe sustained outdoor temperature at or below 5°C. Allow an ordinary resolution opportunity and inspect the Acolyte hat, Winter parka and gloves. End ColdSnap and use HeatWave as needed. Observe the recorded recovery through 5–12°C and above 12°C. Repeat the recovery checkpoint with the alternative outer garment unavailable.
- **Method:** Use the frozen short-recovery checkpoint to observe a qualifying exit before 2,500 ticks have elapsed since Cold entry. Continue sampling through dwell expiry. Record actual temperatures and ticks, including an in-band reversal. No direct membership edits or injected temperature values.
- **Runs:** 1 deterministic pass/fail reproduction per SHA, including both directions and the checkpoint replay.
- **Target:** Acolyte remains active throughout. Cold joins it automatically, both applied rows activate and the pawn wears compatible Acolyte and Winter gear. Cold remains committed inside the deadband and during minimum dwell, then clears on the first eligible sample at or above 12°C. Exactly one committed change per eligible crossing. The parka is replaced or removed without a recurring haul loop.
- **Baseline:** pending

### V3 — Multiple manual states, panic, priority and persistence

- **Claim:** Independent manual memberships, automatic states and applied conditions survive normal editing, panic, temperature changes and reload while respecting clothing priority and protected gear.
- **Metric:** Effective state membership before, during and after panic, selected outer garment, forced-item status, persisted predicates, redundant job count and agreement between overview, Gear and coverage.
- **Method:** Use the frozen fixture's second colonist. Enable Soldier and High Archist independently. Remove and restore Soldier, then apply the screenshot 2 ordering with Soldier above Winter above Standard. Assign actual flak jacket, parka, duster and gloves. On CL record the single-state limitation and perform the supported equivalent operations.
- **Method:** During Cold, observe priority and compatible gloves, move Winter above Soldier and observe the new choice. Save and reload. Preview an empty set and an alternative multi-state set, return to Live and verify actual membership and gear remain unchanged.
- **Method:** Select Acolyte as the manual panic state. Enter panic while Cold is active, save and reload, then warm the map through Cold exit and Hot entry. Exit panic and check restoration. Force the jacket and repeat the conflict. Inspect automatic-state restrictions and the negative Cold predicate on a summer assignment.
- **Runs:** 1 deterministic pass/fail reproduction per SHA.
- **Target:** Independent manual toggles preserve other memberships. Panic replaces only manual membership and restores Soldier plus High Archist alongside the latest automatic state. Cold and Hot never overlap. Higher-priority available gear wins, forced clothing survives, compatible items remain eligible, conditions and dwell history round-trip, previews have no live effects and recurring redundant jobs remain zero.
- **Baseline:** pending

### V4 — Optional one-way import

- **Claim:** Supported CL definitions, applied conditions and explicitly mapped pawn states can be recovered into a fork-native save without modifying the original.
- **Metric:** Imported definition counts, alternative ordering, quantity/filter differences, assignment ordering, manual set cardinality, unresolved references and original-save SHA-256.
- **Method:** Freeze a copy of `Autosave-3.rws` while closed. Independently enumerate its tags, states and Nomi's four assignment references, including `LoadoutState-0`. Import into a clean fork-native fixture, explicitly map Nomi to the selected destination pawn, inspect the result and reload. Include a source pawn with null current state. Record importer absence on the baseline.
- **Runs:** 1 deterministic pass/fail reproduction per SHA.
- **Target:** All supported definitions and predicates preserved. Nomi receives exactly one manual state, Acolyte. The null-state pawn receives none. Automatic membership follows the destination map. No unintended pawn mappings, every unsupported reference reported and identical original-save hash.
- **Baseline:** pending

## Docs

### Parent repository

- `CLAUDE.md` and `README.md` — identify the first mod, independent checkout and approved deployment boundary.
- `STRUCTURE.md` — register the new `scripts/mods/` responsibilities and populated ignored mod directory.
- `docs/ARCHITECTURE.md` — replace the single-writer description with shared safeguards and distinct historical-apply and local-deployment operations.
- `docs/DECISIONS.md` — record option A, independent repository, multi-state correction, 1.7-only support, copy deployment and save boundary.
- `docs/FEATURES.md` and `docs/ROADMAP.md` — record build/deployment capability and replace the pending-research description.
- `docs/GOTCHAS.md` — document SDK mismatch, Waylith logs, CL incompatibility and rollback limitations.

### Mod repository

- `README.md` — quick start using Acolyte plus Cold, conditional Winter, layer priority, installation, removal and CL save warnings.
- `CLAUDE.md`, `AGENTS.md`, `STRUCTURE.md` — development commands, source ownership, layout and review boundaries.
- `docs/ARCHITECTURE.md` — state ownership, effective set composition, activation transitions, map sampling, panic, persistence and optimizer boundaries.
- `docs/DECISIONS.md` — single-predicate choice, stable identities, threshold defaults, dwell semantics, storage behavior, source provenance and upstream merge strategy.
- `docs/FEATURES.md` and `docs/GOTCHAS.md` — automatic-state restrictions, mass toggles, previews, prosthetics, forced apparel, ideology, caravans and interoperability risks.
- `docs/TOOLS.md` and `docs/TESTING.md` — exact SDK and assembly requirements, fixture preparation, isolated launch, acceptance matrix and logs.
- `RELEASING.md` and `CHANGELOG.md` — rebuild against the current game, rerun checks, update notices, tag `vX.Y.Z`, publish matching source when authorized and record package hashes. Rebuild after game updates.

## Open questions / assumptions

| Question | Planned assumption |
|---|---|
| Final name and identity? | Layered Loadouts, `dirtyredz.layeredloadouts`. Finalize before the first persistent fork save. |
| Can a pawn have multiple manual roles? | Yes. Soldier, High Archist, Acolyte and other manual states are independently selectable. |
| Does the original temperature-condition request still apply? | Yes. The owner's correction expresses temperature through automatic state membership and the existing tag-condition popup. |
| Should a single tag support AND conditions? | Defer. One positive or negative membership test per applied row satisfies the demonstrated workflow. |
| Which automatic states ship? | Cold and Hot are essential. Independent Raining, snow and calendar-season states remain optional future work. |
| Are thresholds individual to each pawn? | Shared settings per automatic state, evaluated independently on each map and reflected on every eligible pawn there. |
| What thresholds and units? | Cold enters at 5°C and exits at 12°C. Hot enters at 30°C and exits at 24°C. Each defaults to 2,500 ticks minimum dwell. Use the game's preferred display units. |
| Does panic preserve weather automation? | Yes. Temporarily override the manual subset, continue automatic transitions and restore all prior manual memberships. |
| Should weather override Soldier armor? | Existing applied-row priority decides. Move Winter above Soldier when the parka should win. |
| What happens to removed clothing? | Return it through ordinary vanilla storage behavior without an additional personal wardrobe. |
| What about unconfigured pawns? | Preserve automatic vanilla clothing selection without requiring eligible pawns to manage a hidden policy. |
| Preserve existing CL saves? | Keep originals playable with CL. Start fork-native saves separately. S9 is optional, explicit one-way recovery. |
| Publish the fork? | Local development first. No Workshop upload, external repository creation or push in this implementation scope. |
| Missing .NET 10 SDK? | Establish the prerequisite before building. The installed game runtime cannot substitute for the SDK. |
| What requires owner approval? | Real game installation, live configuration or active-mod changes, subscription changes and publication. Use an approved disposable environment for game verification. |