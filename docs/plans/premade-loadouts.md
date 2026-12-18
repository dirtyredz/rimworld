## Validation (agreed with Skippy 2026-12-18, revised after the owner's save proved not loadable on build-host; supersedes the draft section below)

- Claim: an old-format save opens with every pawn on Custom and tags unchanged; linked pawns, shared edits and Custom restoration survive save/reload.
- Two evidence legs, both measured independently by the `validator`:
  1. **Core-only test colony on build-host** (Dev quicktest + hand-built pawns, states and tags mirroring the owner's setup). Baseline: build and save the colony on `cfd2127` (no premade concept). On `eb5e45e`: (a) load that old save: all pawns Custom, ordered tags/conditions/states identical; (b) create a loadout from a Standard pawn, link others, edit shared once: all linked pawns change, Custom pawns do not; (c) choose Custom on a linked pawn: original tags return; (d) save and reload: links and Custom rows survive.
  2. **Game-free check on a COPY of the owner's save** (`The Marry Band of Pirates.rws`; it needs DLCs build-host lacks): XML-level read of the mod's loadout section using the field names the Scribe code writes: no `premade` node, so every pawn loads as Custom; each pawn's ordered rows reference existing tags/states. It cannot prove the real Scribe load or in-game reference resolution (stated); leg 1 covers behaviour.
- Target: zero unintended state/Custom changes; links survive reload; all owner-save pawns map to Custom with tags unchanged. Baseline: recorded by the validator on `cfd2127`.
- Then: `review-signoff` re-run narrowly on the Validation gate only.

### Owner in-game checklist additions
- Rename a loadout in the manager (Save with a new name) and confirm the Assign column and Edit dialog show the new name for every linked pawn.

---

## Chosen scope: APPROVED by owner 2026-12-18 (Needs You: "Build the full mockup version (manager window, Customize a copy)")

Supersedes the trimmed draft below. Behaviour defaults approved: (1) editing a premade updates every pawn using it, by reference with explicit Save and visible user count; (2) Custom restores the pawn's earlier Custom tags; (3) existing saves open all-Custom. All four Owner-asks rows kept.

Build target = the mockups in docs/mockups/layered-premade-loadouts/ (assign, pawn-picker, custom, manager). Slices S1-S7 of the Full Astra draft apply, with these lead trims (kept from the trimmer, none touches an owner ask):
- S1: do NOT build a general `LoadoutRows` comparison engine; reuse `LoadoutActivation` plus an explicit reorder-requests-recheck. Extract `LoadoutAssignments` only to the extent the single shared mutation path needs it.
- S2/S3: catalog lives on `LoadoutManager` (collection + ID counter + methods); a separate `PremadeCatalog` file only if LoadoutManager nears ~500 lines. Linked-user lookup by scanning all loadout holders (incl. empty definitions, off-map); no reverse-index subsystem.
- S3 includes rename, delete (in-use conversion with confirmation), Customize a copy, Save as new, create from pawn (all in the mockups).
- S4 manager window with staged Save/Cancel as mocked; `AppliedTagList` extraction kept (two editors need it).
- S6 sortable Loadout column, Manage Loadouts header, Edit on the right edge as mocked.
- S7 kept as guards plus explicit "Customize a copy" confirmation for linked pawns; CL-import conversion preview and clipboard-lifecycle hardening stay DEFERRED to Docket.
- Tests: game-free tests for selection/propagation/restore/delete; independent validator ceremony replaced by one owner-save acceptance run + reload (lead decision, matches trimmer). Dispatch in two developer-large phases: Phase 1 = S1-S3 (model, persistence, effects); Phase 2 = S4-S7 (UI).

---

## Chosen scope (DRAFT, lead 2026-12-18; trimmer report .tmp/loadouts-layer/trim-report.md; awaiting owner OK)

No Owner-asks row (1-4) is narrowed or dropped. Build 3 slices; everything under "Full Astra draft" is reference only.

| Item | Decision | Why |
|---|---|---|
| Slice A: save-local named definitions (id, name, rows) on `LoadoutManager`, nullable `premade` ref on pawn `Loadout`, existing Custom rows kept untouched, effective-rows lookup used by every reader, assignment effects, persistence + old-save-opens-as-Custom | KEPT | Asks 1,2,4; Custom recovery is explicit acceptance |
| Guards on alternate writers (overview/paste/mass-paint/CL import skip or disable linked pawns; no silent shared mutation) | KEPT (guards only) | Prevent accidental shared/hidden edits; conversions cut |
| Global tag/state deletion cleans definitions + Custom lists; bill/PawnsWithTags membership stays correct | KEPT | No broken refs |
| Slice B: pawn editor gets Custom/premade dropdown, "Save as new loadout" from current pawn, explicit "Edit shared (N pawns)" live-edit warning using existing row controls | KEPT | Asks 2,4 |
| Slice C: "Loadout" column right of States, dropdown + drag-paint reusing the state column's gesture | KEPT | Ask 3 |
| Basic name validation; focused tests for select/propagate/restore/persistence; owner-save acceptance run + reload | KEPT | Asks 2,4 |
| PremadeCatalog, LoadoutAssignments, LoadoutRows, AppliedTagList extractions | CUT | Subsystems before need; small methods on existing classes |
| Standalone manager window, staged Save/Cancel, user roster/counts, source-pawn chooser | CUT | Pawn editor is the single surface |
| Customize a copy; bulk linked-to-Custom conversion; reverse-index infra | CUT | Not in asks; scan linked pawns (incl. empty defs, off-map) instead |
| Rename, duplicate, delete in-use loadout; sorting; Manage header; Edit relocation | DEFER (Docket) | Add on real friction. Consequence: no delete/rename in v1 |
| CL-import conversion preview; clipboard/lifecycle hardening; per-SHA validator ceremony; broad doc sweep | DEFER (Docket) | One owner-save acceptance run suffices; short doc update after build |
| Mockups | KEPT as planning aid | assign, pawn-picker, custom are in scope; manager.html is reference for later |

### Owner decisions to confirm
1. Shared edits update every pawn using the loadout (recommended: yes, live, with warning). 2. Custom after a premade restores the pawn's earlier Custom tags (yes). 3. Delete/rename deferred for v1: acceptable, or pull basic rename+delete back in?

---

# Full Astra draft (reference)

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | “FOR RIMWORLD mod<br>currently i select states a pawn can have.” — owner via Skippy, 2026-12-18, dk-67aa6506 | S1–S3 | Load the owner's existing colony. Dan retains Soldier + High Archist + Slave, and the Standard pawns retain their existing states and tags. | kept |
| 2 | “but i still have to select the loadout per pawn as well. so i have to for each standard state pawn, i have to add tags to each person.” — same source | S4–S6 | Create one loadout from an equipped Standard pawn, assign it to the owner's roughly dozen Standard pawns, then change one shared row and observe every linked pawn update. | kept |
| 3 | “ideally we need another layer here of Load Outs. maybe another column to the right<br>these loadouts” — same source | S4, S6 | On the real Assign table, select and paint a named loadout immediately right of States without changing any pawn's states. | kept |
| 4 | “so in this screen instead of edit dans loadout with the tags I chould choose a premade load out, or choose custom which returns to this screen where i can select the tags themselves” — same source | S4, S5 | Open Dan's Edit dialog, choose a premade, then choose Custom and recover his original editable priority list, conditions, statistics and coverage. | kept |

## Goal

Add reusable, named, save-local loadouts that share an ordered list of conditioned tags across pawns. Each pawn independently chooses a premade or Custom, retaining its own states, equipment behaviour and editable Custom configuration.

Diagnosis: none (new owner-requested feature).

## Placement

Paths below are relative to `mods/LayeredLoadouts/` unless specified otherwise.

### Model and persistence

| File | Responsibility |
|---|---|
| `Source/Loadouts/PremadeLoadout.cs` — new | Named definition implementing `IExposable` and `ILoadReferenceable`. Stable ID, name, ordered rows and transient linked-pawn membership. |
| `Source/Loadouts/PremadeCatalog.cs` — new | Per-game definition collection, ID allocation, name validation, creation, duplication, rename, deletion and Scribe storage. Owned by `LoadoutManager`. |
| `Source/Loadouts/LoadoutRows.cs` — new, game-free | Ordered row comparison and change calculation using stable tag/state identities and condition values. Handle repeated tags and priority changes. |
| `Source/Loadouts/LoadoutAssignments.cs` — new | Assignment, restoration, cloning, shared edit commits, affected-pawn snapshots and reverse-index maintenance. Extract row mutation responsibilities from `LoadoutComponent` and `LoadoutManager`. |
| `Source/Loadouts/Loadout.cs` | Keep pawn-specific runtime state and saved Custom rows. Expose the selected read-only ordered rows through the existing query API. Extract transition consequences so shared and local edits use the same effects. |
| `Source/Loadouts/LoadoutElement.cs` | Explicit row-copy operation retaining shared Tag and LoadoutState references. Restrict live condition mutation to the owning edit path. |
| `Source/Loadouts/LoadoutComponent.cs` | Pawn adapter, registration after loading, spawn synchronisation and existing warnings. Delegate row changes to assignments. |
| `Source/Loadouts/LoadoutManager.cs` | Own and expose the catalog, initialise indexes, coordinate global tag/state removal and retain existing game-component hooks. |
| `Source/Patches/Pawn_SetFaction_Patch.cs` | Apply default tags only to empty Custom configurations. |
| `Source/Tags/Import/ClImportApplier.cs` | Apply mapped CL rows through explicit pawn-local assignment operations. |

Keep `LoadoutActivation.cs` and `PawnStates.cs` responsible for existing state transitions. Keep apparel, inventory, surgery and bill consumers behind their existing loadout queries.

### Editors and Assign table

| File | Responsibility |
|---|---|
| `Source/GUI/LoadoutEditor/AppliedTagList.cs` — new | Extract row rendering, scrolling, priority drag, condition controls and removal from `Dialog_LoadoutEditor`. Reuse for Custom, shared editing and read-only presentation. |
| `Source/GUI/LoadoutEditor/LoadoutPicker.cs` — new | Common Custom/premade choices, current selection, descriptions and manager entry for the dialog and Assign column. |
| `Source/GUI/Dialog_PremadeLoadouts.cs` — new | Manage definitions and edit a staged ordered tag list, including creation from a pawn. |
| `Source/GUI/Dialog_LoadoutEditor.cs` | Retain pawn navigation, preview, statistics, coverage and warnings. Host picker and Custom editor modes. |
| `Source/GUI/Dialog_SetTagLoadoutState.cs` | Accept an explicit row-change callback and optional preview pawn. Preserve detached/default editing through static `Draw`. |
| `Source/GUI/AssignTable/PawnColumnWorker_PremadeLoadout.cs` — new | Named selection, Edit button, header, compare and drag-paint behaviour. |
| `Source/GUI/AssignTable/PawnColumnWorker_LoadoutState.cs` | Keep state controls, copy/paste and Clear forced. Transfer Edit to the new column and rebalance widths. |
| `Defs/PawnColumnWorkers.xml`, `Patches/PawnTables.xml` | Declare sortable `LL_PremadeLoadout`, relabel the inherited state column and insert the new column immediately after it. |
| `Languages/English/Keyed/PremadeLoadouts.xml` — new | Localised names, actions, hints, confirmations and validation messages. |
| `Languages/English/Keyed/LoadoutUI.xml` | Update existing paste and shared-deletion descriptions. |

### Existing alternate entry points

| File | Responsibility |
|---|---|
| `Source/GUI/AssignTable/LoadoutCopyPaste.cs` | Snapshot the selected rows on copy and route paste through pawn-local edits. |
| `Source/GUI/AssignTable/TagPaste.cs` | Keep game-free applicability and ordered replacement rules consistent with the mutation operation. |
| `Source/GUI/AssignTable/PawnColumnWorker_TagSummary.cs` | Use selected rows for Numbers chips, tooltip and width. |
| `Source/GUI/MainTabWindow_LoadoutOverview.cs` | Read selected rows for sorting and warnings. Invalidate cached row references when ownership changes. |
| `Source/GUI/Overview/Table.cs`, `Chips.cs`, `Drag.cs` | Replace direct list writes and unowned condition changes. Preserve group actions, drag semantics and source-specific highlighting. |
| `Source/GUI/TagEditor/MassAssignment.cs` | Preserve exact-condition assignment and expose linked-row protection. |
| `Source/GUI/TagEditor/Dialog_DeleteTag.cs` | Explain deletion from saved Custom lists and named definitions. |
| `Source/GUI/Dialog_ImportClTags.cs` | Preview and confirm which mapped pawns will become Custom. |

No existing code file approaches 800 lines. The largest is `ThinkNode_LoadoutRealisation.cs` at 416. `LoadoutManager.cs`, `Dialog_LoadoutEditor.cs` and `Loadout.cs` are 264, 254 and 251 lines respectively. Extract responsibilities above despite the available space. The existing overview and tag editor already span large partial classes, so keep new assignment rules outside their partials.

### Mockups — separate visual dispatch

In the **parent repo**, use `docs/mockups/layered-premade-loadouts/`. Produce `index.html` and four linked HTML screens with matching PNG renders. Follow `docs/mockups/layered-loadouts-v2/` for local SVG assets, typography, gallery navigation, charcoal panels, gold selections, cyan automatic-state badges, coloured grips and amber conflicts. Render individual screens at 1920×1080 and inspect the dialogs at 1024×768.

| Screen | Required composition |
|---|---|
| `assign.html` | Recreate the context of shots 9–10. Show adjacent **Edit Loadout States** and **Manage Loadouts** headers with sortable **States** and **Loadout** captions. Include copy/paste, the combined Soldier + High Archist + Slave row, Acolyte, Slave and roughly a dozen Standard rows. Show a mixture of Custom and named assignments, an open selector and a highlighted paint gesture. Keep Edit at the right edge. |
| `pawn-picker.html` | Use shot 11's portrait, arrows, title **Edit Dan's Loadout** and close control. Show Custom first, then named choices with selected marker, tag count, linked-pawn count and the selected definition's ordered condition summary. Include **Manage Loadouts**, **Customize a copy** and **Save as new loadout**. Display Dan's actual states separately. |
| `manager.html` | A roughly 900×660 game-unit window, bounded to screen. Left pane about 260 wide with named definitions, usage counts, New and From pawn. Right pane with editable name, shared-use warning, Add Tag, ordered conditional rows, drag grips, remove controls, Save and Cancel. Show rename, deletion confirmation with affected count and a chooser for the source pawn. |
| `custom.html` | Reproduce shot 11's editable layout with a compact **Loadout: Custom** picker above Pawn Stats / Add Tag / Coverage. Show Winter conditioned on Cold AUTO, High Archist conditioned on High Archist, Soldier, Standard and Medicine as pictured. Preserve preview, conflict banner, weight, stat effects and current states. Include Save as new loadout without obscuring existing controls. |

Use **Standard kit** as the example loadout name so viewers can distinguish it from the Standard state. The screenshots establish the visual reference. Acceptance uses the real colony.

## Sequence

### S1 — Separate selected rows from pawn runtime state — essential

1. Introduce a read-only ordered `Rows` property on `Loadout`. Initially it returns the existing Custom list. Keep `AllElements`, `ElementsWith`, `AllTags`, `IndexOf`, `ApparelStanding`, `ConfiguresApparel` and derived item queries consistent with it.
2. Move insert, remove, reorder, replacement and condition changes behind `LoadoutAssignments`. Make the stored list private once callers migrate.
3. Migrate every direct `.elements` reader and writer listed in Placement, including the overview's concrete `List` layout parameter and its condition dialog without an editor.
4. Introduce game-free ordered change calculation. Snapshot active rows before mutation and compare afterwards by semantic identity, preserving multiplicity. A clone with identical values causes no equipment churn. An active priority reorder requests reevaluation even though the existing `LoadoutActivation.Compare` uses set membership and would miss it.
5. Retain existing pending-removal protection, prosthetic-decline handling, immediate-resolve setting and warning behaviour. Avoid clearing declines on ownership-only changes.

**Gate** — existing Custom editing, activation, priority and paste tests pass before introducing a shared definition.

### S2 — Persist named definitions and links — essential

**Save contract**

| Owner | Scribe key | Meaning |
|---|---|---|
| `LoadoutManager` | `premadeLoadouts` | Deep collection of named definitions, default empty. |
| `LoadoutManager` | `nextPremadeId` | Independent persistent ID counter following existing ID allocation conventions. |
| `PremadeLoadout` | `id`, `name`, `elements` | Stable ID, display name and deep ordered `LoadoutElement` rows. Unique load ID prefix `LL_PremadeLoadout_`. |
| Pawn `Loadout` | `elements` | Existing deep Custom rows, retained even while linked. |
| Pawn `Loadout` | `premade` | Nullable Scribe reference to a definition. Missing or unresolved means Custom. |

Reuse existing row serialization, including tag/state references, active and inactive polarity and legacy `switchValue` handling. Keep `manualStates`, panic fields, pending removals, update flags and declined prosthetics unchanged.

- Existing Layered Loadouts saves open entirely in Custom. Never infer links from matching names, tags or states.
- Resolve references before registration. During `PostLoadInit`, prune missing tag references in both kinds of list. Restore automatic states silently through the current provider path.
- Register each linked pawn against its resolved definition, including pawns linked to empty definitions. Keep registration per game and remove discarded references. Avoid relying on `LoadoutManager.instance` before `FinalizeInit`.
- Validate trimmed nonempty names, case-insensitive uniqueness within the catalog and reserved Custom. Renames preserve identity. Allow loadout names matching state or tag names.
- Keep the catalog save-local. Existing cross-game tag transfer stays unchanged.

**Tradeoff** — retaining dormant Custom rows increases save size slightly and requires cleanup during global deletions. It makes switching reversible and protects the owner's existing per-pawn work.

### S3 — Make shared edits and equipment effects coherent — essential

Implement these operations as the single model contract.

| Action | Result |
|---|---|
| Choose a premade | Link by reference. Keep the pawn's saved Custom rows untouched. |
| Choose Custom | Unlink and restore that pawn's saved Custom rows. Enter the existing editor. |
| Customize a copy | Clone the currently selected ordered rows into Custom and unlink. Confirm replacement if saved Custom differs. |
| Save as new loadout | Clone current selected rows under a new name and link the source pawn after successful creation. |
| Create from pawn in manager | Clone selected rows from the chosen pawn. Leave its assignment unchanged until explicitly selected. |
| Save shared edits | Commit the staged definition once and update every linked pawn. |
| Delete an unused definition | Confirm and remove. |
| Delete an in-use definition | Confirm the affected count and any overwritten Custom configurations. Convert each linked pawn to an independent copy of the current shared rows, then remove the definition. Cancel leaves everything unchanged. |

For each shared commit, collect users and snapshot **all** their previous effective rows before changing the definition. Apply the change once, then evaluate each pawn independently with its own active states. Use the same effect path as S1.

- Maintain `PawnsWithTags` from selected rows, including inactive conditioned rows. Exclude dormant Custom rows. Preserve existing per-tag bill semantics, including existing repeated-row cases. Prevent additional registrations from assignment and reload.
- Preserve borrowed, off-map, caravan, transporter and resurrectable pawn references. The current `AllColonistLoadouts()` covers only living free colonists, and `pawnTags` cannot identify users of an empty definition. Neither is sufficient for shared membership.
- For global tag deletion, clean every definition, including unused ones, and every retained Custom list. Snapshot affected users first. Retain bill suspension and existing notifications.
- For manual-state deletion, preserve panic restoration, remove membership and reset affected conditions to Any in both storage locations. Continue protecting Cold and Hot.
- A named assignment never changes manual or automatic membership. Panic continues overriding the manual subset only. Shared edits during panic evaluate the panicking pawn's effective set.
- Keep `ApparelAuthority` gating, apparel priority, forced/locked safeguards, item availability and surgery logic unchanged. Their existing query facade must see the selected rows. Preserve policy fallback when the optimizer anchors fail.

**Gate** — switching, equal-copy, shared reorder, deletion and divergent-state tests pass without introducing a second equipment resolver.

### S4 — Build the shared manager and reusable row editor — essential

1. Extract `AppliedTagList` from the pawn editor. Supply the ordered rows, optional pawn preview and mutation callbacks. Keep hovering, scrolling, item icons, active-state fading, priority grips and exact condition editing.
2. Give `Dialog_SetTagLoadoutState` an explicit mutation owner. Retain detached editing for tag defaults and the mass-assignment condition selector.
3. Implement the manager as specified in `manager.html`. Start blank definitions empty. Add tags using `TagDefaults` unless explicit row conditions were copied.
4. Stage definition edits on cloned rows. **Save** validates and commits once. **Cancel** discards the draft. Rename and delete identify the definition by stable ID.
5. Show **Used by N pawns** and an expandable pawn list. Ensure the manager works with zero definitions and zero current users.
6. Distinguish editing a row's condition from opening the existing global Tag editor. Label global item-definition changes as affecting every use of that tag. Those edits retain their current immediate behaviour.

**Tradeoff** — management uses a staged row list while the existing global Tag editor remains live. Extending transactions into item definitions would enlarge this feature substantially.

### S5 — Put the picker in Dan's Edit dialog — essential

Open `Dialog_LoadoutEditor` in picker mode, with the current choice selected. Custom is always available, including when no premades exist.

- Selecting Custom opens the current editor with its assignment strip and Save as new loadout action.
- Selecting a named choice immediately assigns it and displays its ordered rows read-only. Keep state preview, statistics, coverage and conflict inspection available. Offer **Edit shared loadout** with the user count and **Customize a copy**.
- Keep the existing 532×738 bounded central dialog dimensions where possible. Allocate roughly 36 game units for the compact selector in editor mode and take space from the scrollable list. Preserve usable statistics and the current-states footer.
- Reuse the existing editor constructors. Assign, overview, gear tab, hotkey, previous/next arrows and colonist-bar navigation all reach the same picker. On pawn change, discard obsolete row references and refresh the selection. A detached condition dialog must never mutate a previous pawn or definition.

Existing `Panel_PawnStats`, `Panel_ShowCoverage`, `ApparelCoverage`, `BodyPartCoverage`, `Panel_GearTab`, `ThingSelectionUtility_Patch` and `ColonistBarClicker_Patch` remain consumers of the editor shell.

### S6 — Add the Assign column and painting — essential

Insert `LL_PremadeLoadout` immediately right of `CL_EditLoadoutState`. Rename the old caption **States** and use **Loadout** for the new one.

| Property | States | Loadout |
|---|---|---|
| Minimum width | 115 plus existing 90 authority allowance and 26 primed-paste allowance | 145 including Edit |
| Preferred width | 245 plus existing authority allowance | 220 including Edit |
| Header | Edit Loadout States | Manage Loadouts |
| Sorting | Existing effective-state comparison | Named choices alphabetically, Custom last ascending, stable pawn-name tie-break |
| Left click | Existing checklist | Custom and named choices |
| Left drag | Existing manual-state paint | Paint the source assignment |
| Right click | Existing map/caravan checklist | Open the manager focused on the current definition |

Keep the 65-unit minimum header with a 32-unit management button and 50-unit Edit control. Preserve copy/paste and Clear forced on the state side. Use existing label truncation and full-name tooltips.

Capture the source assignment at mouse-down. Painting a premade links each eligible target once. Painting Custom restores each target's own Custom list. Never copy the source pawn's Custom rows through this gesture. Release cancels painting outside the table. Avoid re-sorting underneath an active paint gesture.

Verify narrow layouts with both apparel authority modes and paste primed. Adjust preferred widths before sacrificing access to controls.

### S7 — Protect linked assignments across alternate editors — essential

| Existing operation | Behaviour |
|---|---|
| Assign/overview copy | Capture independent row snapshots, including order and exact conditions. Preserve left-click replace and right-click subset/add options. |
| Paste | Apply to Custom targets as today. Require explicit conversion of linked targets before changing their rows. Identical paste stays disabled. Reset stale clipboard state on game change or referenced tag/state deletion. |
| Overview add/remove/reorder/condition | Keep operations available for Custom. On linked rows, offer Customize a copy with confirmation before applying the requested edit. |
| Overview multi-selection and drag | Show affected linked count and request one conversion confirmation for the operation. Preserve Ctrl-copy and successful-target-before-source-removal rules. Cancel leaves all targets and source intact. |
| Tag editor mass paint | Show linked pawns with their current exact-condition checkbox and a linked indicator. Protect them from accidental checkbox painting. Provide explicit conversion before local changes. |
| State painting and mass assignment | Continue changing manual states only. |
| CL import | Preview which mapped linked pawns with incoming rows will become Custom. Confirm once before committing. Clone selected rows, append imported rows in source order and preserve existing manual-state merge and panic restrictions. State-only mappings retain their link. |

Invalidate overview warning caches when row ownership changes even if values compare equal. Include the source pawn in drag highlighting because multiple pawns can now display the same row object.

**Tradeoff** — bulk tag operations require explicit conversion for linked pawns. The dedicated loadout column provides the fast bulk path without silently breaking links.

## Tests

Add game-free source links in `Tests/LayeredLoadouts.Tests.csproj`. Keep all linked files free of Verse, RimWorld and Unity references. Exercise production selection and comparison rules directly.

| Test file | Coverage |
|---|---|
| `Tests/PremadeLoadoutTests.cs` — new | Identity through rename, name validation, empty definitions, independent Custom restoration, shared propagation, independent clone, deletion conversion and cancellation. |
| `Tests/PremadePersistenceTests.cs` — new | Round-trip the production save values and reference identities. Cover missing legacy fields, ID zero, empty and missing references, ordered conditional rows, inactive conditions, repeated tags and multiple pawns sharing one definition. |
| `Tests/LoadoutRowsTests.cs` — new | Semantic equality across clones, addition/removal, repeated rows, reorder-only change, conditional activation under different pawn states and no-op commits. |
| `Tests/LoadoutUiTests.cs` | Replace/add/selected paste, immutable clipboard snapshot, Custom paint semantics and linked-target protection. |
| `Tests/LoadoutActivationTests.cs` | Shared-row changes under manual, automatic and panic sets, preserving existing resolve policy. |
| `Tests/ClImportTests.cs` | Confirm mapped-row append order, unmapped targets, state-only mappings and linked conversion planning. |

Follow `StatePersistenceTests.cs` for game-free value round trips. These tests cannot establish Verse Scribe correctness. Require the actual old-save → new-save → reload exercise below.

Keep existing apparel priority, policy-anchor, item-availability, temperature, tag-default and editor-selection suites green.

## Verification

From the parent repo, run the documented fast gate serially after each buildable slice.

```powershell
.\scripts\mods\build.ps1 -Mod LayeredLoadouts
dotnet test .\mods\LayeredLoadouts\Tests\LayeredLoadouts.Tests.csproj -c Release
```

For a separate mod worktree, pass its path through `-ModDir` and run the corresponding test project there.

Require zero build errors, staged XML and assembly read-back, passing tests and an explicit account of any skipped installed-game checks. Run `dk check` before pushing.

On an authorised test installation using copies of the owner's saves:

1. Load an existing Layered Loadouts save. Compare Dan and the Standard cohort against their original ordered tags, conditions, manual states, equipment and warnings.
2. Create Standard kit from a real Standard pawn. Paint the remaining Standard pawns and inspect a pawn with different active states using the same definition.
3. Change priority and a condition in the manager. Confirm the runtime equipment and preview agree for each pawn. Confirm an unrelated Custom pawn remains unchanged.
4. Exercise Custom restoration, Customize a copy, shared rename, deletion cancellation and confirmed deletion.
5. Save and reload with both linked and Custom pawns, including an empty shared definition. Confirm links, retained Custom rows, bills and condition references survive. Repeat with panic active.
6. Check copy/paste, overview group actions, mass paint, CL import from a real CL save copy, global tag/state deletion and off-map users.
7. Inspect Assign and all four editor states at normal owner resolution and 1024×768. Check `Player.log` for unresolved references, duplicate IDs, exceptions and apparel authority status.

No deployment, game launch or live-save modification is part of this planning dispatch.

## Validation

- Claim: The owner can configure the Standard cohort from one shared loadout and maintain it with one edit while preserving independent pawn states and Custom configurations.
- Metric: Number of individual tag additions required after creating the shared loadout, number of linked pawns reflecting a shared edit, and count of unexpected state or Custom changes.
- Method: Independent validator uses the same owner-save copy on RimWorld 1.7 before and after the change. Record the actual Standard cohort size and baseline rows. Create Standard kit from one existing pawn, assign it through the new column, change one existing condition and priority, inspect every linked pawn, restore Dan's Custom configuration, save and reload. Capture Assign, manager, Dan's editor and relevant save-reference evidence. On the pre-change SHA record the equivalent existing workflow and absence of shared assignment.
- Runs: 1 per SHA for deterministic workflow acceptance.
- Target: Zero individual tag additions after creation, all linked pawns reflect the single saved edit, zero unintended state or Custom changes, and all assignments survive reload.
- Baseline: pending

## Docs

| File | Update |
|---|---|
| Mod `STRUCTURE.md` | Catalog, assignments, row comparison, shared editor, Assign column and linked tests. |
| Mod `docs/ARCHITECTURE.md` | Definition ownership, pawn reference and Custom fallback, transition effects and reverse indexes. |
| Mod `docs/DECISIONS.md` | Reference sharing, retained Custom rows, explicit forks, deletion and import semantics. |
| Parent `STRUCTURE.md` | Register `docs/mockups/layered-premade-loadouts/` alongside the existing v2 gallery. |
| Parent `docs/FEATURES.md` | Describe reusable named loadouts and distinguish built, tested and independently validated status. |
| Parent `docs/GOTCHAS.md` | Record real-save round-trip requirements, empty-definition membership and dormant Custom cleanup. |
| Parent `docs/DECISIONS.md` | Record the agreed ownership and assignment model after owner confirmation. |

The parent `CLAUDE.md` still describes the mod folder as uncreated. The existing mod repo and its current structure are authoritative for this plan.

## Open questions / assumptions

| Owner decision | Recommended default |
|---|---|
| Should editing a named loadout update everyone using it? | **Yes.** Reference sharing with an explicit Save and visible user count. |
| What should Custom mean after using a premade? | **Restore the pawn's previous Custom tags.** Offer Customize a copy separately for starting from the premade. |
| What should happen when deleting a loadout in use? | **Keep current equipment intent.** Convert users to independent copies after explicitly confirming any overwritten Custom configurations. |

All owner asks remain kept under these defaults. Assignment is independent of state membership. No automatic Standard-to-loadout mapping, cross-save loadout library or nested loadouts are assumed.

The plan is supplied through the configured read-only `dirtyredz60` dispatch for `docs/plans/premade-loadouts.md`. Docket commands could not recognise the sandbox checkout as a Git worktree, so the existing item body was read directly. No item changes, builds, tests or mockups were performed.