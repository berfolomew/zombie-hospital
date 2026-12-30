# Zombie Hospital — fixed authored-map inspection prototype

## Active map design

The active floors are deliberately authored connected gameplay layouts. The supplied source-plan images remain available as references/provenance, but they are not constraints on the current freeform room arrangement and the maps are not claimed to be exact architectural reconstructions. The viewer renders continuous floor inside each map boundary; room walls define room enclosures and open floor areas form circulation space.

## Current map totals

| Floor | Rooms | Room objects | Corridor/open-area objects | Display total |
|---|---:|---:|---:|---:|
| Clinical and diagnostic | 37 | 259 | 29 | 288 |
| Outpatient clinic | 44 | 274 | 8 | 282 |
| Inpatient rehabilitation | 29 | 389 | 8 | 397 |
| **Total** | **110** | **922** | **45** | **967** |

Room-object totals count the manifest `rooms[].objects` inventory only. Corridor/open-area fixtures are separate `corridor_furnishings` records and are not included in the 922 room-object target. The viewer and smoke test display/reconcile the combined total (967).

The clinical map no longer includes Main Entrance (the isolated bottom-row room) or Office 701, as requested. The outpatient south row has furnishings in all ten rooms, using authored office and examination-room layouts.

## Furnishing and equipment

Dental Clinic 201, Laundry 501, and X-Ray 601 have dedicated equipment inventories. Nine representative models were selected and their manufacturer dimensions recorded in `objects.json` and `EQUIPMENT_MODEL_REFERENCE.md`. The FWFC tube-stand floor footprint remains provisional because its complete rail/base plan dimensions were not available in the product documentation.

`ROOM_LAYOUT_REUSE_INDEX.json` records 17 groups of rooms whose authored object types, normalized anchors, rotations, footprints, and placement classes match exactly. The same design can be reused for rooms of the same intended type/function; unique object-instance IDs remain assigned per room.

A total of 45 corridor/open-use-area fixtures are authored: 32 wall-adjacent fixtures and 13 floor-level furnishings in the clinical-floor waiting/play areas. Open-use-area furnishing remains incomplete on the other floors.

The seven Four-Patient Rooms now share one exact 30-object four-station layout. The three Single Patient Rooms now share one exact eight-object single-station layout. Group Patient Room remains unchanged pending clarification of its function/capacity.

## Prototype features

- Three-floor selection, source-plan reference overlay, room inspector, and furnishing inventory.
- Wall and door rendering with multiple openings per wall.
- Furnishing footprints and placement-class markers.
- Zoom, pan, fit-to-view, and tablet touch support.
- Authored baseline export; no generation or random spawning controls.
- Baseline-preserving JSON and machine-readable report export.

## Validation limits

The static validator checks data consistency, door openings, room coverage, and map bounds. Godot smoke tests check project import/runtime startup. Neither certifies a calibrated navigation mesh, collision-safe tactical pathfinding, physical accessibility, or real-world dimensions. Geometry remains uncalibrated `abstract_feet`.

The map is fixed and authored. Future randomized runs may only change/rearrange the objects already present in the selected map. Every catalogue object is eligible for every map square; room labels and room zones do not restrict placement. The interactive unrestricted build-mode editor has not yet been implemented.
