# Geometry Review Notes — Current Authored Map Baseline

## Current totals

- Clinical and diagnostic: 37 rooms, 259 room furnishing instances.
- Outpatient clinic: 44 rooms, 274 room furnishing instances.
- Inpatient rehabilitation: 29 rooms, 389 room furnishing instances.
- Total room-only inventory: 110 rooms and 922 room furnishing instances.
- Separate corridor/open-use-area inventory: 45 records (32 wall-adjacent and 13 floor-level).
- Combined authored instance records across rooms and corridor/open areas: 967.

## Active geometry authority

The current floor geometry is a deliberately authored connected gameplay layout. The original source-plan images are retained as reference/provenance material, but they are not active constraints on the current freeform room arrangement. Do not describe the active maps as exact architectural reconstructions of those plans.

Room geometry remains `abstract_feet` and is not physically calibrated. Real-world equipment dimensions may be stored in the object catalogue, but those dimensions do not establish that a room can accommodate the equipment until the map geometry is calibrated to a known scale.

## Boundary and access history

- Inpatient rehabilitation perimeter follows the outer walls of the room blocks; the redundant outside hallway ring was removed.
- Outpatient clinic top, bottom, and right edges meet the room backs; the left-side circulation strip remains.
- Clinical/diagnostic removed the isolated bottom-row Main Entrance and Office 701.
- Rooms open directly onto circulation floor where the authored layout provides a hallway-facing opening. Room-to-room links remain only where a direct circulation opening is not used.
- Door records and wall openings are checked for internal consistency by the static validator.

## Repeated room designs

`ROOM_LAYOUT_REUSE_INDEX.json` records 17 groups whose repeated rooms already share exact furnishing layouts. Reuse means copying the authored design for the same room type/function, while retaining unique object-instance IDs in each room. It does not mean generating rooms or populating rooms at runtime.

## Validation limits

Static data validation checks internal references, room/manifest alignment, door openings, room totals, furnishing totals, and map bounds. Godot smoke testing checks project import/runtime startup. Neither certifies collision-safe tactical pathfinding, physical accessibility, source-plan fidelity, or real-world dimensions.

## Patient-room redesign

The seven Four-Patient Rooms now share one exact 30-object design with four complete patient stations. The three Single Patient Rooms now share one exact eight-object design with one patient station each. Group Patient Room was left unchanged because its intended function/capacity remains unresolved. The layouts are normalized authored arrangements; physical fit is not certified while geometry remains uncalibrated.

## Outstanding geometry and furnishing decisions

- Physical rehabilitation gym and central sterile processing department still need their intended map spaces identified.
- `EXPL. RM` remains an unresolved source label.
- Group Patient Room's intended function/capacity remains unresolved.
- Outpatient and inpatient corridors/open-use areas still need their floor-level furnishing pass.
