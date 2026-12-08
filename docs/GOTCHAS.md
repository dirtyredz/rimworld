# Gotchas
- RimWorld may be running; never write configs or launch the game while it is.
- 1.7 is an engine swap (Waylith): a missing 1.7 tag does not mean broken, and a 1.7 tag does not mean tested.
- HugsLib unofficial fork shares the original packageId; never run both.
- Never drop a mod as "redundant" without checking the replacement has the same defs (Doors Expanded has double doors; More Door Variants does not, 2026-12-07).
- ModsConfig.xml can hold the same packageId twice with different case (keyz182.KeyzAllowUtilities); it throws a duplicate-key error on the Mods page. Colonist bar visibility is a per-save toggle (bottom-right icon row), not in Prefs.xml.
