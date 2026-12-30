# Zombie Hospital — source-faithful connected-map prototype

## Active map design

The supplied floor plans remain the spatial authority. Existing retained rooms preserve their source-derived positions, proportions, groupings, and broad relationships. The viewer renders continuous floor inside each map boundary; the room walls define room enclosures and open floor areas form circulation space.

## Current map totals

| Floor | Rooms | Furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 37 | 259 |
| Outpatient clinic | 44 | 274 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **110** | **832** |

The clinical map no longer includes Main Entrance (the isolated bottom-row room) or Office 701, as requested. The outpatient south row now has furnishings in all ten rooms, using existing office and examination-room layouts as templates.

## Boundary and access refinements

- Inpatient rehabilitation: perimeter trimmed to the outer room walls; the unnecessary outer circulation ring is removed.
- Outpatient clinic: top, bottom, and right boundaries trimmed to the room backs; the left-side circulation strip is retained.
- Clinical/diagnostic: the isolated bottom-row Main Entrance and Office 701 are removed; the bottom boundary now aligns with the remaining room row.
- Hallway-facing doors are retained or added for rooms that can open directly to circulation. Room-to-room links are limited to rooms that need a connection through another room: 6 links on clinical/diagnostic, 6 on outpatient, and 5 on rehabilitation (including the east shower/service connection).
- Each door is backed by a corresponding wall opening. Room-to-room connection metadata is regenerated symmetrically.

Ten identified clinical rooms now have authored furnishing inventories, including the seven earlier room-specific layouts and the new Dental Clinic 201, Laundry 501, and X-Ray 601 layouts. The two changing rooms retain their room identities and authored furnishings.

Dental Clinic 201, Laundry 501, and X-Ray 601 now have dedicated equipment inventories rather than generic storage/empty layouts. The new catalogue footprints are explicitly provisional pending model selection.

A further 32 original wall-adjacent fixtures and 13 new floor-level open-area furnishings are authored for corridors and open-use areas across all three maps. They are stored separately from room-local object anchors and rendered in geometry coordinates. Open-use-area seating and full floor furnishing are not yet complete.

## Prototype features

- Three-floor selection, source-plan reference overlay, room inspector, and furnishing inventory.
- Wall and door rendering with multiple openings per wall.
- Furnishing footprints and placement-class markers.
- Zoom, pan, fit-to-view, and tablet touch support.
- Authored baseline export; no generation or random spawning controls.
- Baseline-preserving JSON and machine-readable report export.

## Validation limits

The static validator checks data consistency, door openings, room coverage, map bounds, and expected furnishing counts. Godot smoke tests check project import/runtime startup. Neither certifies a calibrated navigation mesh, collision-safe tactical pathfinding, physical accessibility, or real-world dimensions. Geometry remains uncalibrated `abstract_feet`.

The map is fixed and authored. Future randomized runs may only change/rearrange the objects already present in the selected map. Every catalogue object is eligible for every map square; room labels and room zones do not restrict placement.
