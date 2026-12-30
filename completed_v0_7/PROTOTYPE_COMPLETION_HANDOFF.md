# Prototype Handoff — Source-Faithful Hospital Map

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 hospital map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## 1. Corrected map direction

The source floor plans remain the authority for the locations and spatial relationships of the rooms they show. The earlier freeform connected-layout pass was too broad: it moved rooms into a generic row-and-spine arrangement and discarded the source plan's organization.

The source-derived room coordinates have now been restored from the last source-faithful geometry revision. Missing architecture may be added to complete the map, but existing rooms must retain their source positions, relative relationships, and approximate proportions.

## 2. Current room and baseline totals

| Floor | Rooms | Baseline instances |
|---|---:|---:|
| Clinical and diagnostic | 39 | 221 |
| Outpatient clinic | 44 | 210 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **112** | **730** |

The authored furnishing baseline has not been moved or rewritten by this geometry restoration.

## 3. Restored source-based geometry

- Clinical and diagnostic: 39 rooms, with the source plan's ward, emergency, operating/delivery, diagnostic, support, exam, entrance, and waiting-area relationships restored.
- Outpatient clinic: 44 rooms, with the paired north/east/west wings, central reception and service core, and south room row restored to source-based positions.
- Inpatient rehabilitation: 29 rooms, with the north patient-room row, west patient-room/support group, central staff-support rooms, east washrooms/support spaces, and south activity/group rooms restored to source-based positions.

The source-based geometry also restores the earlier corridor, wall, doorway, and room-connection annotations. The viewer now renders all openings on a wall rather than assuming a wall can have only one opening.

## 4. Map completion implemented

The viewer now uses explicit map bounds matching the Tiled source canvases (96 × 79 for clinical/diagnostic and 96 × 63 for outpatient and rehabilitation). The entire enclosed map is rendered as continuous default floor, with a perimeter wall around the map. The floor is not restricted to the authored corridor rectangles; large open areas remain usable as public/staff circulation space.

The room geometry audit found 9 clinical rooms and 1 rehabilitation room with no door record. Door openings and records have now been added without moving the source-derived room footprints. The outpatient map already had door coverage for all rooms. The static validator now fails if a room has no door record, if a door lacks its corresponding `room_a` wall opening, or if a room extends outside explicit map bounds.

This completes the current map-geometry foundation and room-door coverage pass. It does not certify a calibrated navigation mesh, collision-safe pathfinding, or real-world accessibility. The geometry remains uncalibrated `abstract_feet`.

## 5. Procedural furnishing boundary

Procedural furnishing remains intentionally blocked. Per-object eligibility, population, placement, condition, and relocation values remain owner-decision-required. Do not invent defaults or infer eligibility from `home_room`. Preserve all 730 authored baseline instances.

## 6. Geometry limitations

The geometry uses uncalibrated `abstract_feet`. It is not a construction plan and does not certify tactical collision safety, physical accessibility, or real-world dimensions. Source alignment and game navigation need separate validation.

## 7. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit generated caches, temporary exports, or machine-specific paths.
## 5. Procedural furnishing boundary

Procedural furnishing remains intentionally blocked. Per-object eligibility, population, placement, condition, and relocation values remain owner-decision-required. Do not invent defaults or infer eligibility from `home_room`. Preserve all 730 authored baseline instances.

## 6. Geometry limitations

The geometry uses uncalibrated `abstract_feet`. It is not a construction plan and does not certify tactical collision safety, physical accessibility, or real-world dimensions. Source alignment and game navigation need separate validation.

## 7. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit generated caches, temporary exports, or machine-specific paths.
