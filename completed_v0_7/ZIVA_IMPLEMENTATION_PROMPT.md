# Ziva Implementation Assignment — Authored Map Alteration System

## Governing architecture

Zombie Hospital uses fixed, complete, authored hospital maps. Every room, corridor, open-use area, and initial object inventory is authored before a run.

Do not build a map generator. Do not generate rooms, choose room contents, populate empty rooms, or spawn new object instances.

Randomization is limited to changing/rearranging object instances already present in the selected authored map. The existing manifest is the complete source inventory for each run. Altered output must preserve traceability to every original instance.

## Required placement rule

Every catalogue object may be placed on every square of every map. No placement restriction may be based on room type or identity, an object's home_room field, corridor/open-use-area identity, a predefined zone or slot within a room, or an object's original authored position.

All four cardinal rotations are available. Built-in, architectural, wall-mounted, ceiling-mounted, and variable-mounted catalogue classifications do not lock an object to its original coordinate. A mounted object may be represented in a detached floor state when appropriate.

A placement may be rejected only for map bounds, physical footprint fit, or an explicit overlap/stacking rule. Current geometry is abstract and uncalibrated, so do not claim exact square-level physical fit or collision safety.

## Read first

- README.md
- README_PROTOTYPE.md
- MAP_ALTERATION_SPEC.md
- map_placement_policy.json
- room_furnishing_manifest.json
- objects.json
- component_library.json
- the three fixed geometry JSON files

## Implementation workflow

1. Inspect the branch and current files before making changes.
2. Preserve all authored map geometry and baseline inventories.
3. Implement only a bounded alteration step that operates on existing instance IDs.
4. Never create additional object instances or change the source manifest.
5. Keep each changed instance traceable to its original baseline record.
6. Run the Python validator, Godot import/smoke test, and application where available.
7. Report exact files changed, test results, commit, and remaining limitations.

## Acceptance requirements

- No procedural map, room, or room-content generation.
- No random object spawning.
- Altered output's instance-ID set exactly matches the selected map's baseline instance-ID set.
- Any object can be moved to any map square without room/zone restrictions.
- Baseline source data remains unchanged.
- All changes are reproducible from the same seed and authored inputs.
- No claim of calibrated geometry or collision safety without supporting tests.
