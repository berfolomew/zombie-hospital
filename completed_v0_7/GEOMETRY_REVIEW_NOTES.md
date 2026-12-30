# Geometry Review Notes — Source-Faithful Restoration

## Current direction

The source floor plans remain the authority for existing room locations, proportions, groupings, and broad spatial relationships. Existing source-derived room footprints have been preserved.

## Current room totals

- Clinical and diagnostic: 39 rooms.
- Outpatient clinic: 44 rooms.
- Inpatient rehabilitation: 29 rooms.
- Total: 112 rooms and 730 authored baseline furnishing instances.

## Completed map foundation

- Explicit map bounds match the Tiled source canvases: 96 × 79 (clinical/diagnostic) and 96 × 63 (outpatient and rehabilitation).
- The full enclosed map area is rendered as continuous floor by default.
- A perimeter wall encloses the map, with gaps retained at authored exterior door locations.
- Existing room walls and authored door openings remain in place.
- All 112 rooms now have at least one door record; the 9 missing clinical doors and 1 missing rehabilitation door were added at existing room walls without moving the room footprints.
- Every door record is checked against a matching opening in its `room_a` wall.
- Corridor rectangles remain optional visual annotations; they are not the only walkable floor areas.

## Validation boundary

The static validator checks room-door coverage, door-to-wall-opening correspondence, explicit map bounds, and existing data integrity. The Godot smoke test checks project import/runtime startup. These checks do not certify a calibrated navigation mesh, collision-safe tactical pathfinding, physical accessibility, or real-world dimensions. Geometry uses uncalibrated `abstract_feet`.

Procedural furnishing remains blocked until owner-approved per-object rules are supplied. Preserve all authored baseline instances.
## Limits

The geometry uses uncalibrated `abstract_feet`. Connectivity and visual alignment do not certify physical scale, collision safety, or tactical pathfinding. Procedural furnishing remains blocked until owner-approved per-object rules are supplied.
