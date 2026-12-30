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

## 4. Remaining map-completion work

**The floors are not yet certified as fully connected.** The restored source geometry preserves the original spatial arrangement, but its room-connection records still contain disconnected groups. The next implementation pass must:

1. Identify the disconnected room groups on each floor.
2. Add corridor segments in genuine blank/open areas between the source rooms.
3. Add door openings where rooms meet those corridors.
4. Add wall runs to define missing room and corridor boundaries without moving source rooms.
5. Connect all circulation areas into a navigable network.
6. Synchronize the completed geometry with Tiled and the Godot viewer.
7. Validate physical door-to-corridor intersections and graph reachability.

A connection graph alone is insufficient: every new door must correspond to an actual wall opening and physically meet its corridor. Existing source rooms must not be shifted merely to make a simplified corridor template easier to build.

## 5. Procedural furnishing boundary

Procedural furnishing remains intentionally blocked. Per-object eligibility, population, placement, condition, and relocation values remain owner-decision-required. Do not invent defaults or infer eligibility from `home_room`. Preserve all 730 authored baseline instances.

## 6. Geometry limitations

The geometry uses uncalibrated `abstract_feet`. It is not a construction plan and does not certify tactical collision safety, physical accessibility, or real-world dimensions. Source alignment and game navigation need separate validation.

## 7. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit generated caches, temporary exports, or machine-specific paths.
