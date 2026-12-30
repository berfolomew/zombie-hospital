# Geometry Review Notes — Floor Boundary and Access Refinement

## Current totals

- Clinical and diagnostic: 37 rooms, 214 furnishing instances.
- Outpatient clinic: 44 rooms, 274 furnishing instances.
- Inpatient rehabilitation: 29 rooms, 299 furnishing instances.
- Total: 110 rooms and 787 furnishing instances.

## Boundary changes

- Inpatient rehabilitation perimeter now follows the outer walls of the room blocks; the redundant outside hallway ring is removed.
- Outpatient clinic top, bottom, and right edges now meet the room backs; the left-side circulation strip remains.
- Clinical/diagnostic removed Main Entrance (isolated bottom row) and Office 701; bottom boundary now meets the remaining room row.

## Door and access changes

Rooms now open directly onto circulation floor wherever a suitable hallway-facing wall is available. Room-to-room links are retained only for rooms that cannot open directly to circulation: six undirected links on clinical/diagnostic, six on outpatient, and five on rehabilitation. The rehabilitation fifth link preserves access for the east shower/service room group. Door records have matching openings, and room connection metadata is symmetric.

## Outpatient furnishing completion

All ten rooms in the south row previously had zero object instances. They now use the existing office or examination-room baseline object sets and normalized footprint conventions. No new catalogue objects were created.

## Validation limits

Static validation checks room totals, furnishing totals, door-to-wall-opening correspondence, and map bounds. Godot smoke testing checks project import/runtime startup. Neither certifies collision-safe tactical pathfinding, physical accessibility, or real-world dimensions. Geometry remains uncalibrated `abstract_feet`.

Procedural generation remains blocked until owner-approved per-object population and placement rules are provided.
