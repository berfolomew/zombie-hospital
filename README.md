# Zombie Hospital — Source-Faithful Hospital Map

This repository contains the Zombie Hospital game project and its hospital-map foundation.

## Active map work

The three supplied floor-plan images are the spatial authority for existing rooms. Their positions, proportions, groupings, and broad spatial relationships must be preserved. Missing architectural details—hallways, wall segments, doors, and genuinely missing rooms—may be added in plausible open areas to complete the maps. Do not replace the source layout with a generic rearranged floor plan.

The current working map prototype and handoff are documented in:
- `completed_v0_7/README_PROTOTYPE.md`
- `completed_v0_7/PROTOTYPE_COMPLETION_HANDOFF.md`

The Godot 4.8 prototype supports three-floor inspection, room selection, furnishing inspection, source-plan overlays, corridor/wall/door rendering, zoom/pan, and baseline export. It is not yet the finished procedural generator or playable room.

## Current floor inventory

| Floor | Rooms | Authored furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 39 | 221 |
| Outpatient clinic | 44 | 210 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **112** | **730** |

## Important limits

- Existing room locations and source spatial relationships are authoritative.
- Corridor and doorway connectivity still requires completion and validation.
- Geometry uses uncalibrated `abstract_feet`; it is not construction geometry and does not certify tactical collision safety.
- Procedural furnishing remains blocked until owner-approved per-object population, placement, condition, and relocation rules are supplied.
- Preserve the 730-instance authored furnishing baseline exactly.

## Validation

```bash
python completed_v0_7/validate_prototype_data.py
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

Continue development on `repair-v0-7-foundation`. Do not merge or push to `main` without explicit owner approval.
