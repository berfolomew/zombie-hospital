# Prototype Handoff — Source-Faithful Hospital Map

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 hospital map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## 1. Map direction

The source floor plans remain the authority for existing room locations, proportions, groupings, and broad spatial relationships. Those room footprints have been preserved. Missing architectural structure may be added without rearranging source-derived rooms.

## 2. Current room and baseline totals

| Floor | Rooms | Baseline instances |
|---|---:|---:|
| Clinical and diagnostic | 39 | 221 |
| Outpatient clinic | 44 | 210 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **112** | **730** |

The authored furnishing baseline has not been moved or rewritten by this geometry pass.

## 3. Completed map foundation

The viewer uses explicit map bounds matching the Tiled source canvases (96 × 79 for clinical/diagnostic and 96 × 63 for outpatient and rehabilitation). The entire enclosed map is rendered as continuous default floor, with a perimeter wall around the map. The floor is not restricted to authored corridor rectangles; larger open areas remain available as public/staff circulation space.

All 112 rooms now have at least one door record. The geometry audit found 9 clinical rooms and 1 rehabilitation room with no door record; door openings and records were added at existing room walls without moving their footprints. Outpatient already had full door coverage. The static validator now checks room-door coverage, matching `room_a` wall openings, and room containment within explicit map bounds.

The Godot viewer renders the source image overlay, room footprints, walls, door markers, optional corridor annotations, furnishing footprints, and supports zoom/pan/touch input. Godot smoke tests have passed for the floor/perimeter changes; the latest map-bounds viewer revision is being checked separately.

## 4. Validation boundary

This completes the current map-geometry foundation and room-door coverage pass. It does not certify a calibrated navigation mesh, collision-safe pathfinding, or real-world accessibility. Geometry uses uncalibrated `abstract_feet` and is not a construction plan.

## 5. Procedural furnishing boundary

Procedural furnishing remains intentionally blocked. Per-object eligibility, population, placement, condition, and relocation values remain owner-decision-required. Do not invent defaults or infer eligibility from `home_room`. Preserve all 730 authored baseline instances.

## 6. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit generated caches, temporary exports, or machine-specific paths.
