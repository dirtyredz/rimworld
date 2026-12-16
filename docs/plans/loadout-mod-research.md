# Loadout mod research: Compositable Loadouts (CL), apparel policy, weather automation

Research with Sonnet (general-purpose), Compositable Loadouts. Read-only; nothing in the game, Steam folders or config was changed. Date: 2026-12-16. Game: RimWorld 1.7.5028 rev893.

## Summary and recommendation

- **CL has open source under LGPL-3.0**: https://github.com/simplyWiri/Loadout-Compositing (public, not archived, last push 2026-10-28, 14 stars). The 1.7 `Inventory.dll` in the repo is the same size (302,592 bytes) as the workshop copy. Forking is allowed.
- **Why both columns exist:** CL does not replace vanilla apparel policy. It sits on top. The policy is still a **hard filter**: CL will only fetch and wear apparel that the pawn's apparel policy allows (`ValidApparelFor` checks `pawn.outfits.CurrentApparelPolicy.filter.Allows(apparel)`). CL has a warning string for the clash ("{pawn}'s outfit {x} will prevent them from equipping {y} added by the tag {z}"). So the practical rule is: the policy must allow everything the loadout wants. The author does not plan to change this (see Vanilla policy interaction).
- **Winter/summer automation:** CL cannot do it today. A "Loadout State" is a user-named label that a pawn holds one of at a time; it is changed only by hand, by mass-assign, or by the panic button / Better Pawn Control emergency toggle. Nothing in CL reads temperature, weather or season.
- **But the hook is simple.** Setting `Loadout.SetState(LoadoutState)` is public, and states are plain objects in `LoadoutManager.States`. A tiny driver that calls `SetState("Winter")` / `SetState(null)` based on temperature would work.
- **Recommendation: (B) a small add-on mod on top of CL** (a C# GameComponent that flips a "Winter" state per map by temperature with hysteresis, plus a loadout state the owner already has the UI for). About 1 to 2 days of work, low risk, no fork to maintain. Fall back to **(A) fork** only if the owner wants to change CL's own behavior (for example the "policy is a hard filter" rule, or per-pawn temperature thresholds in the UI). (C) from scratch is not justified: CL already solved the hard parts (apparel conflict resolution, rank upgrades, surgery, bills).
- A cheap alternative to try first is (D): the existing 1.6 mod "Outfitted" scores apparel by temperature automatically, but it competes with CL for the same decision and is 1.6 only. Not recommended alongside CL.

## Verified vs inferred facts

| Fact | Status | Evidence |
|---|---|---|
| Repo, license LGPL-3.0, active | Verified | `gh repo view`; About.xml `<url>`; LICENSE in workshop folder |
| Workshop 1.7 DLL matches repo 1.7 DLL | Verified (size only) | Both 302,592 bytes; repo has "Add binary" commit 2026-10-28 |
| CL calls vanilla `JobGiver_OptimizeApparel` scoring and requires policy `filter.Allows` | Verified | `ThinkNode_LoadoutRealisation.cs`, `OptimizeApparel_ApparelScoreGain_Patch.cs` |
| States are manual; no weather/temperature hook | Verified | `LoadoutState.cs`, `LoadoutElement.cs`, `Loadout.cs`, `LoadoutManager.cs`, README, English.xml |
| CL calls `PawnApparelGenerator.CalculateNeededWarmth` (seasonal warmth) only to feed vanilla scoring | Verified | `SatisfyLoadoutClothingJob` |
| Vanilla 1.7 has `Pawn_OutfitTracker.CurrentApparelPolicy`, `OutfitForcedHandler`, `ApparelPolicy`, `JobGiver_OptimizeApparel.neededWarmth/CalculateNeededWarmth/SatisfiesNeededWarmth` | Verified | Identifier strings found in the 1.7 `Assembly-CSharp.dll` metadata (copy, read-only grep) |
| Vanilla `ApparelPolicy` has no temperature-range field | **Inferred** | No temperature-related identifier on the policy type found; Core English keys show only `ApparelPolicy`, `ApparelPolicyTitle`, `ApparelPolicyTip` (no temperature option). Not decompiled. |
| Vanilla pawns auto-choose warmer/cooler apparel via the warmth score (needed warmth from tile temperature and month) but never remove warm clothing unless something better exists | Inferred | Known 1.x behavior plus a community report (search result below); the identifiers above exist but the logic was not read |
| Steam page says "ignore apparel policy" was asked and declined | Secondhand | Search-engine summary of the Steam comments; the Steam pages returned HTTP 429 when fetched, so not read directly |
| Outfitted/Misstall's Wardrobe features | Verified from Steam pages; both show a "removed from community" notice | See Existing mods |

## Source and license

- Repo: https://github.com/simplyWiri/Loadout-Compositing (default branch `main`, solution `Loadout-Compositing.sln`, C# in `Source/`, one project `Inventory.csproj`, namespace `Inventory`, assembly `Inventory.dll`). The repo also carries all of CL's Defs, Patches, About, Languages and per-version DLLs (1.4 to 1.7).
- License: the LICENSE file in the workshop folder is the **GNU LGPL v3** (7,633 bytes, same as repo). No author copyright line in the file; About.xml credits Wiri (author) and DrowsyCorgi/NotooShabby (Awesome Inventory influence) and Madman666 (textures).
- What LGPL-3.0 means for the owner (my plain-language reading, not legal advice):
  - You may fork, modify and redistribute (including a Workshop upload), as long as the fork stays under LGPL-3.0 (or GPL-3), keeps the license text and notices, states that you changed it, and ships or offers the source.
  - A separate add-on mod that only *references* `Inventory.dll` and does not include CL's code is an "Application" using a library; it can have any license.
  - For private personal use none of this matters.
- README invites contributions ("happy to accept contributions ... reserve the right to be unbelievably annoying and picky"), so an upstream PR is also possible. Owner rule: the owner does not use pull requests for their own repos; a contribution to someone else's repo would be the only exception.
- Existing forks: at least `JonnyJalapeno/Loadout-Compositing` (Combat Extended ammo; issue #111 asks the author to merge it). The Steam page also lists CL as incompatible with Awesome Inventory and Combat Extended.
- Open upstream bug that matters: issue #125, 1.6 only ("Loadout Overview tab breaks the entire play UI, classes missing from the 1.6 DLL"). The owner is on 1.7, so not affected.

## Architecture

All paths relative to `Source/`.

- **Data model**
  - `Tags/Tag.cs`, `Item.cs`, `ItemMember.cs`, `Filter.cs`, `ItemPreset.cs`: a Tag is a named list of Items; an Item is an ordered list of alternatives ("One of: flak vest / chestplate"), a quality/HP filter and a quantity. Prosthetics are also items (installed by surgery).
  - `Loadouts/Loadout.cs` plus `LoadoutComponent.cs` (a ThingComp on every pawn): the pawn's ordered list of `LoadoutElement`s (tag + optional state condition). Order in the list is the tag priority.
  - `LoadoutElement.cs`: `Active(currentState)`; if `state == null` the tag is "any" (always active), else active when the pawn's current state equals / does not equal the element's state.
  - `LoadoutManager.cs` (GameComponent): global tag list, state list, bill links, panic state.
  - `GearAssignment.cs`: decides which held things satisfy which items and which are surplus to unload.
- **How pawns actually get apparel**
  - `Defs/ThinkTreeDefs.xml` inserts `ThinkNode_LoadoutRealisation` into `Humanlike_PostDuty` at priority 100.
  - `AI/ThinkNode_LoadoutRealisation.cs`: skips colonists in emergencies (bleeding, starving); re-checks each pawn every 10-15k ticks, or immediately when `Loadout.NeedsUpdate` (state changed, tag changed, "Satisfy loadout now"). Order of work: unload items no longer wanted, then wear apparel (candidate list from map by def, scored with vanilla `JobGiver_OptimizeApparel.ApparelScoreGain`, rank-upgrade swaps), then fetch non-apparel items (`TakeInventory`/`Equip`), then unload surplus. Jobs used: vanilla `Wear`, `TakeInventory`, `Equip` and `CL_UnloadInventory`.
- **Harmony patches (`Patches/`)**: the key ones are `OptimizeApparel_ApparelScoreGain_Patch` (postfix on `ApparelScoreRaw`: multiplies the score of loadout apparel by tag priority so vanilla does not undo it), `OptimizeApparel_TryGiveJob_Patch` (transpiler: optionally drops apparel not in the loadout, setting "Only wear items found in loadout"), `FirstUnloadableThing_Patch`, bill patches, and BPC / PUAH / RPG Inventory / BWM integrations.
- **UI**: `PawnColumnWorker_LoadoutState` (the column in the Assign tab, added by `Patches/PawnTables.xml` replacing `MedicalCare` with `MedicalCare, GapSmall, CL_EditLoadoutState`), `Dialog_LoadoutEditor`, `Dialog_TagEditor` (48 KB, the largest file), `Dialog_LoadoutStateEditor`, `ApparelCoverage` (the grid), `MainTabWindow_LoadoutOverview`.
- Size: roughly 80 C# files; GUI is the bulk. A fork's real maintenance cost is mostly UI and per-RimWorld-version breakage (the author maintains DLLs for 1.4 to 1.7 and 1.7 needed a patch fix in issue #119).

## Vanilla policy interaction

- Vanilla 1.7 still renamed outfits to "apparel policies" and each pawn has `pawn.outfits.CurrentApparelPolicy` (verified identifier). The Assign tab column "Apparel policy" is vanilla's own `PawnTableDef` column; CL adds its column next to it and does not remove or hide it (`Patches/PawnTables.xml`).
- CL **layers on** vanilla, it does not replace it:
  1. **Filter:** `ValidApparelFor` rejects apparel the policy does not allow, so the policy is a veto on loadout apparel (verified in source).
  2. **Scoring:** CL's patch multiplies the vanilla score for apparel that is in the loadout so loadout items win over what vanilla would pick, and optionally (setting) forces non-loadout apparel to a score of -1000 so pawns strip it.
  3. **Forced/locked apparel and the policy's "forced" list** still go through vanilla (`OutfitForcedHandler`, `AllowedToAutomaticallyDrop`).
  4. **Warning:** `OutfitDisallowsKit` string shows when a tag asks for something the policy forbids.
- Why both exist (inferred reasoning): CL's non-apparel features (items, weapons, medicine, prosthetics, bills) have no vanilla equivalent, and a lot of vanilla and other-mod code (outfit stands, Ideology role requirements, Royalty title apparel, `forcedHandler`, quest/gear logic) reads the policy. Dropping it would break those. Changing the policy to an "allow all" and using loadouts alone gives a loadout-only workflow, which is probably what the owner actually wants.
- **Practical fix for the confusion (no code):** set every pawn's policy to one "Allow everything" policy and let loadouts decide, or enable CL's "Only wear items found in loadout" setting (verified setting name: `onlyItemsFromLoadout`). Caveat: Royalty/Ideology apparel requirements (title, role) still need the policy/roles to allow those items. Not tested in-game.
- Author's explanation (secondhand): via a search summary, users asked for loadouts to ignore apparel policy; the author said outfit stands are very manual and it is not planned. Also issue #117 (loadout switching by current job, e.g. mining) was closed "too invasive & complicated, this is not going to happen". I could not read the Steam pages directly (HTTP 429).

## States and temperature automation

### CL state model (verified)

Checked against raw source on `main` (2026-12-16). The compiled workshop DLL was not decompiled (only size-matched earlier), so VERIFIED means "in the repo source".

- **One state per pawn: VERIFIED.** `Loadout.currentState` is a single `LoadoutState` field (`Loadouts/Loadout.cs:13`), saved by `Scribe_References.Look(ref currentState, ...)` (`Loadout.cs:198`). `Loadout.SetState` (`Loadout.cs:48-66`) replaces it (`currentState = state`, line 61). `panicMode`/`priorState` (`Loadout.cs:19-20,177-192`) only remember the state to return to. No list or set of states exists.
- **What the per-tag condition references: VERIFIED.** The pawn's single current state, never another tag. A `LoadoutElement` holds `tag`, `state` (null = "any" = always active) and `activeCondition` (`StateInactive`/`StateActive`) (`Loadouts/LoadoutElement.cs:6-17`). `Active(currentState)` (`LoadoutElement.cs:25-35`): `state == null` gives true, else `Equals(currentState, state)` or its negation. `LoadoutState.Equals` compares by name (`LoadoutState.cs:91-93`).
- **"Active when [Acolyte] is [Active]" in the screenshot is a state, not a tag: VERIFIED.** The popup is `Dialog_SetTagLoadoutState.Draw` (`GUI/Dialog_SetTagLoadoutState.cs:94-139`): "Active when", a dropdown of `LoadoutManager.States` (lines 167-195), "is", an Active/Inactive toggle. "Acolyte" is a state that shares a name with the tag; tag and state names are separate namespaces. "any" means `state == null`.
- **Evaluation: VERIFIED, on demand, no cache, no tick.** `Loadout.Elements`/`Tags`/`Items` are LINQ over `elements.Where(e => e.Active(currentState))` (`Loadout.cs:24,32-37`), recomputed per access. The only timers are the think node's per-pawn 10-15k tick re-resolve and the `needsUpdate` flag (`AI/ThinkNode_LoadoutRealisation.cs:55,84-100`). `SetState` diffs which elements changed activeness, queues unloading of non-apparel items of newly inactive tags (`Loadout.cs:68-78`), and sets `needsUpdate` only if the setting `immediatelyResolveLoadout` is on.
- **States are global and behaviorless: VERIFIED.** `LoadoutManager.states` (`Loadouts/LoadoutManager.cs:24,140`) is a plain list; `Dialog_LoadoutStateEditor` only creates, renames, deletes states and picks the panic state (`GUI/Dialog_LoadoutStateEditor.cs:26-123`). Deleting a state nulls element conditions and resets pawns to null (`LoadoutManager.cs:97-119`).
- **Callers of `SetState`: VERIFIED.** Assign-tab column and mass-assign (`GUI/PawnColumnWorker_LoadoutState.cs:38-58`, via `pawn.SetActiveState`), panic mode (`LoadoutManager.cs:216-255`), `RemoveState`. Nothing reads temperature or weather.
- **Panic-mode caveat for a driver: VERIFIED.** `SetState` returns early while `panicMode` is true (`Loadout.cs:49-52`), so a driver is ignored during panic, and `DeactivatePanicMode` restores the stale `priorState` (`Loadout.cs:185-188`).
- **Why the Winter vs Acolyte clash is real: VERIFIED as a consequence.** A driver setting "Winter" overwrites the single slot, so every tag conditioned on "Acolyte" turns inactive. Tags set to "any" (like Winter in the screenshot) are always on, so a manually always-on Winter tag works but cannot be auto-toggled.
- **Fork extension point: INFERRED from the source layout.** The choke point is `LoadoutElement.Active(LoadoutState)`; callers pass `currentState`, and preview code passes a state (`Loadout.cs:35,148-162`). Multiple simultaneous states need: `Active` taking a set of manual states plus computed flags, `Loadout.currentState` becoming a set (with a save migration from the old field), `SetState` diffing over the set, the column and tag-condition UI, and a per-map temperature driver that sets `needsUpdate` on a flip.

- **What a state is:** `LoadoutState` is just `{ id, name }`. `Loadout.currentState` is the pawn's one active state. Each tag on a pawn can be set to: any (always on), "active when state = X", or "active when state is not X". In the screenshots "[any]" means no condition; "[High Archist state]" means active only while the pawn is in the High Archist state. The state list is global, edited with "Edit Loadout States" (`Dialog_LoadoutStateEditor`). New states have no automatic meaning.
- **How set:** the "current loadout" column button (`PawnColumnWorker_LoadoutState`), right-click to mass-assign a state to all pawns on a map or caravan, the panic state (`LoadoutManager.TogglePanicMode`, hotkey, optionally BPC emergency toggle), and `LoadoutManager.RemoveState` resets pawns to null.
- **How evaluated:** `Loadout.SetState` diffs which elements change active/inactive, queues non-apparel items from newly-inactive tags for unloading, and sets `needsUpdate` if the setting "Immediately resolve loadout when changed" is on. Otherwise the pawn re-resolves on the 10-15k tick timer. Apparel is not "removed" directly: the vanilla scoring and `Wear` job swap layers when a different tag's apparel becomes the best candidate.
- **No existing hook** for temperature/weather/season. No ThingDef/def-extension, no events, no API; only public C# methods (`Loadout.SetState`, `Loadout.RequiresUpdate`, `LoadoutManager.States`, `LoadoutComponent` on each pawn via `pawn.TryGetComp<LoadoutComponent>()`). That is enough for an add-on.
- **What an add-on would look like (B):**
  1. On startup ensure a state named "Winter" (or use an existing one) via `LoadoutManager.States`.
  2. A GameComponent ticks (for example every 250-2500 ticks per map): read `map.mapTemperature.OutdoorTemp` (or `SeasonalTemp`) and use hysteresis (for example below 5 C enter winter, above 12 C leave) so pawns do not flip-flop.
  3. For each colonist: `comp.Loadout.SetState(winter or null)` then `RequiresUpdate()`.
  4. Owner sets winter tags to "active when Winter" and summer tags to "active when not Winter".
  Risk (VERIFIED, `Loadout.cs:13,61`): states are a single per-pawn slot, so this conflicts with the owner's existing "High Archist"/"Soldier" states: the pawn can only be in one state. A combined state ("High Archist + Winter") or a second dimension would be needed, which is the honest argument for a fork (A), where a state could become a set of flags with a computed "Cold" flag.
- **Fork alternative (A), the clean design:** add a second condition type to `LoadoutElement` (for example `ActiveCondition.WhenCold` / `WhenHot`, or a `ConditionDef`-driven provider) evaluated on demand alongside the pawn's manual state, with a per-pawn/per-map temperature read and hysteresis. This composes with existing states, which is the real fix for "pawn is both a High Archist and needs a parka". Touches `LoadoutElement`, `Loadout`, `Dialog_LoadoutEditor` (picker), saving, and strings.

## Vanilla temperature handling (item 4)

- Inferred (not decompiled) but consistent with verified identifiers: vanilla `JobGiver_OptimizeApparel` computes `neededWarmth` from `PawnApparelGenerator.CalculateNeededWarmth(pawn, tile, twelfth)` (the coldest temperature expected in the current twelfth of the year at that tile) and `ApparelScoreRaw` penalizes insufficient insulation and mildly rewards extra. This is why pawns do put on a parka as the season turns. It acts only within what the apparel policy allows, and only swaps when something scores better, so clothing a pawn already wears may stay on after a warm-up and a policy "ban" of parkas will not stop wearing them unless the policy drops them (the pawn then removes disallowed items).
- I found **no** "temperature range" setting on 1.7 apparel policies. Core English language keys (`Dialogs_Various.xml`) have only `ApparelPolicy`, `ApparelPolicyTitle`, `ApparelPolicyTip`; `ComfyTemperatureRange` in `ITabs.xml` belongs to the pawn's Character tab. The "auto-set by comfortable range" and "Dress for weather" options named in the task were not found in Core 1.7 and are unverified; I believe they do not exist in vanilla.
- Community-confirmed workaround: swap a pawn's policy manually (Steam thread: https://steamcommunity.com/app/294100/discussions/0/3192494671073621458, and winter guides at rimworldhub.com). So vanilla's "automatic" behavior is the warmth score above plus manual policy swaps.
- DLC defs (Royalty, Ideology, Biotech, Odyssey) exist under `Data/` but I did not search them for apparel-temperature logic.

## Existing mods

| Mod | What it does | 1.6 | 1.7 | Notes |
|---|---|---|---|---|
| Outfitted (Just's workshop, id 3546414006) https://steamcommunity.com/sharedfiles/filedetails/?id=3546414006 | Stat-weight scoring per outfit; auto temperature range from map seasonal temp +/- offset (default 20), or fixed range; scores heat and cold | Yes | A comment (Oct 12) says it needs updating; a fan-made UI fix exists | Steam page shows a "removed from community" notice (visible to owner of the item only, uncertain). Not mentioned as CL-compatible. Competes with CL for the same decision. Author refers to a successor "Outfit Manager" (not researched). |
| Misstall's Wardrobe (MimikuWo, 3804292275) https://steamcommunity.com/sharedfiles/filedetails/?id=3804292275 | Wardrobe storage, summer/winter/extreme-heat/sleep/combat outfits, auto switch by outdoor temp with adjustable thresholds; pawns walk to a wardrobe | Yes | Not stated | Requires own clothing + wardrobe furniture; page shows the same removal notice. A whole different workflow; not CL-aware. |
| Seasonal Adaptive Apparel (melia_romulans, 3718751122) https://steamcommunity.com/sharedfiles/filedetails/?id=3718751122 | A "Seasonal" apparel policy with hysteresis | 1.6 | unknown | Page now says removed for guideline violations. Do not rely on it. |
| Dress for the Weather (Continued) https://github.com/emipa606/DressForTheWeather | Only dresses NPC caravans/guests for the weather, not colonist outfits | 1.6 | Repo says updated for 1.7 | Not a solution for colonists. |

Not found / not verified: "Pawn Rules", "Smart Outfits", "Outfit Emergency", "Change Dresser" as temperature-switching mods; I did not locate Workshop pages for them. Awesome Inventory states: CL's About says it is incompatible with CL (both manage loadouts), so not an option. Better Pawn Control (BPC) has "schedule/zone/emergency" switching and CL integrates with its emergency toggle only; BPC does not switch loadouts by weather in anything I read. Compatibility with 1.7 for all of the above beyond what is stated is unverified.

## Options

| Option | What | Effort | Pros | Cons / risk | Fits the two owner problems? |
|---|---|---|---|---|---|
| **A. Fork CL** | Fork `simplyWiri/Loadout-Compositing` (LGPL-3.0), add a temperature/season condition type and optionally relax the policy filter and hide the policy column | ~1 to 2 weeks for a clean version; ongoing merge cost every RimWorld update | Full control: condition composes with states; can fix both problems in the UI | Must keep LGPL notices; maintain a 300 KB-DLL-sized UI codebase and per-version breakage; Steam Workshop split (two mods doing the same thing, cannot run both) | Both (a) and (b) |
| **B. Add-on mod on top of CL (recommended)** | C# GameComponent referencing `Inventory.dll` (public API), drives a "Winter" state by temperature with hysteresis | ~1 to 2 days | Smallest change; keeps the author's updates; any license; easy to disable | One state per pawn (clashes with "High Archist"/"Soldier" states unless states are doubled up); depends on CL's internal class names (could break on CL updates); does not touch the policy confusion | (b) yes with caveat; (a) only via the no-code advice |
| **C. From scratch** | New loadout mod modeled on CL concepts | Several weeks | Perfectly tailored | Re-solves apparel layer conflicts, UI, surgery, bills, saves; highest risk; no benefit over A | Both, at highest cost |
| **D. Existing mod / vanilla** | Use vanilla warmth scoring + "Allow everything" policy + CL tags; or Outfitted/Misstall's Wardrobe | Hours | No code | Outfitted/Wardrobe conflict with CL decisions and are 1.6-tagged / flagged on Steam; vanilla never auto-removes warm gear | Partially |

**Recommendation:** first do D's no-code part (one "Allow everything" policy for all pawns) to remove the policy confusion, then build **B**. If, after trying B, the single-state limitation hurts (and it likely will for the Soldier/High Archist pawns), upgrade to **A** with a condition-based element rather than adding more states.

## Open questions for owner

1. Do you want winter switching **per colony** (one temperature threshold) or per pawn (for example mountain/indoor workers)? Per colony is the cheap version.
2. Should winter gear be a **layer added on top** (parka over the soldier kit) or a **replacement** of the soldier kit? Layering is what the coverage grid supports.
3. Are you OK with a pawn losing its "High Archist" state while it is in "Winter" (option B), or must both apply at once (this pushes toward the fork A)?
4. Is hysteresis (for example enter below 5 C, leave above 12 C) and a daily check enough, or do you want heat-wave/cold-snap reaction within hours?
5. Do you want to publish the result to the Workshop (LGPL obligations for a fork) or keep it local?
6. Should we first confirm in-game that setting every policy to "Allow everything" plus "Only wear items found in loadout" gives you the behavior you expect, before any code?

## Sources

- CL repo: https://github.com/simplyWiri/Loadout-Compositing (README, `Source/Loadouts/*`, `Source/AI/ThinkNode_LoadoutRealisation.cs`, `Source/Patches/OptimizeApparel_*`, issues #111, #117, #119, #125)
- Workshop item: https://steamcommunity.com/sharedfiles/filedetails/?id=2679126859 (changelog https://steamcommunity.com/sharedfiles/filedetails/changelog/2679126859)
- Local files read: workshop folder `About/About.xml`, `LICENSE`, `Defs/*`, `Patches/PawnTables.xml`, `Languages/English/Keyed/English.xml`, `1.7/Defs/*`; game `Data/Core/Languages/English/Keyed/*` and `Assembly-CSharp.dll` identifier strings (read-only grep on a temporary copy, since deleted).
- Mods: Outfitted https://steamcommunity.com/sharedfiles/filedetails/?id=3546414006 ; Misstall's Wardrobe https://steamcommunity.com/sharedfiles/filedetails/?id=3804292275 ; Seasonal Adaptive Apparel https://steamcommunity.com/sharedfiles/filedetails/?id=3718751122 ; Dress for the Weather https://github.com/emipa606/DressForTheWeather
- Vanilla: https://rimworldwiki.com/wiki/Minimum_Comfortable_Temperature ; https://rimworldwiki.com/wiki/Apparel
