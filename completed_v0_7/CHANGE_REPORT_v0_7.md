# v0.7 Authored Map Change Report

## Governing design

The maps are fixed and fully authored. The system does not generate map geometry, rooms, room contents, or new object instances. Randomized runs may only change/rearrange instances already present in the selected map.

## Current package changes

- Preserved three fixed authored floor maps and their authored room geometry.
- Added 32 authored wall-adjacent corridor/open-use-area fixture records and 13 floor-level furnishings in clinical-floor waiting/play areas: 45 corridor/open-area records total.
- Reworked seven previously empty, identified room inventories.
- Added nine dedicated catalogue objects for dental treatment, commercial laundry, and general radiography.
- Selected representative real-world models and recorded manufacturer dimensions for all nine dedicated equipment objects in `EQUIPMENT_MODEL_REFERENCE.md` and `objects.json`. The DEL MEDICAL FWFC tube-stand footprint remains provisional because the public manufacturer page does not provide a complete rail/base plan dimension.
- Authored room-specific inventories for Dental Clinic 201, Laundry 501, and X-Ray 601.
- Added `ROOM_LAYOUT_REUSE_INDEX.json`, recording 17 groups of repeated rooms whose object types, normalized anchors, rotations, footprints, and placement classes already match exactly. Each room retains unique instance IDs; this index is a design reference, not a generator.
- Added map-wide placement policy: every catalogue object is eligible for every map square. Room identity, room type, home-room affinity, and room-local zones are not placement restrictions.
- Removed the old random placer configuration, object-generation profiles, and object-generation specification.
- Removed the seed/check-generation UI and changed prototype export to emit authored baselines only.

## Current totals

- 139 catalogue object types.
- 110 rooms.
- 922 room furnishing instances within rooms.
- 45 separate corridor/open-use-area fixture instances (32 wall-adjacent and 13 floor-level), 967 authored records combined.
- Template room furnishing counts: 259, 274, and 389; corridor fixture counts: 29, 8, and 8.

## Patient-room redesign

- Replaced the generic two-bed inventory in the seven four-patient rooms with a shared 30-object, four-station layout.
- Replaced the two-bed inventory in the three single-patient rooms with a shared eight-object, single-station layout.
- The seven four-patient rooms and three single-patient rooms now have exact matching designs within their respective room types. Their instance IDs remain unique.

## Remaining furnishing work

- Continue replacing placeholder or unsuitable inventories, prioritizing room types that do not yet have a suitable authored baseline.
- Match the physical rehabilitation gym and central sterile processing department to their intended spaces before assigning those functions; do not infer the assignments from room size alone.
- Resolve the meaning of `EXPL. RM` and the intended function/capacity of Group Patient Room.
- Continue floor-level corridor/open-area furnishing across outpatient and inpatient maps.
- Calibrate map geometry before claiming that measured real-world equipment fits a particular room or tactical square. The FWFC tube-stand rail/base footprint also needs its dimensioned installation drawing.

No map geometry was procedurally generated or altered by these furnishing changes.
