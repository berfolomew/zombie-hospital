# Prototype Completion Handoff — Freeform Connected Hospital Map

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 hospital map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## 1. Active map design

The source plans are historical references only and no longer constrain the active geometry. Their image overlays are disabled by default.

All three floors use the same deliberate freeform layout pattern:
- Two continuous circulation spines, one along each side of the room wings.
- Cross-corridors spanning between the spines.
- Rooms arranged in rows and bottom-aligned to their cross-corridor.
- One dedicated corridor-access door per room, placed directly on the corridor-facing wall.
- Each door has a matching wall opening; no door is left opening into an unconnected gap.
- Clinical waiting/play areas are represented as open-use bays attached to the final cross-corridor.

The room IDs, room names, dimensions, baseline furnishing counts, and normalized furnishing placements are preserved. Only the freeform room coordinates, walls, doors, and circulation structures are newly authored.

## 2. Current geometry totals

| Floor | Rooms | Wall records | Tiled wall segments | Doors | Corridor/open-use zones | Baseline instances |
|---|---:|---:|---:|---:|---:|---:|
| Clinical and diagnostic | 39 | 156 | 195 | 39 | 14 | 221 |
| Outpatient clinic | 44 | 176 | 220 | 44 | 11 | 210 |
| Inpatient rehabilitation | 29 | 116 | 145 | 29 | 8 | 299 |
| **Total** | **112** | **448** | **560** | **112** | **33** | **730** |

Tiled wall segments are split around the door openings. The Godot map viewer draws corridor surfaces, room boundaries, wall segments, and door markers. The circulation graph has 145 nodes and 162 edges; every room is connected to a cross-corridor and every cross-corridor intersects both circulation spines.

## 3. Integrity checks added

The static validator now checks:
- Every room has a unique corridor door.
- Each door lies on that room's corridor-facing bottom wall.
- Each door matches a wall opening of the same center and width.
- Each door point lies directly inside a corridor zone.
- The circulation graph has no unreachable nodes and includes every room.
- Tiled corridor and door object counts match geometry.
- Tiled wall-segment counts account for gaps at every door opening.
- Room coordinates and floor dimensions remain synchronized across geometry, Tiled, and floor templates.

The authored furnishing baseline remains unchanged at 730 instances.

## 4. Prototype features

- Three-floor selection and map view.
- Corridor, room, wall, and door rendering.
- Room labels and selectable room inventory inspector.
- Baseline furnishing footprints and placement-class markers.
- Zoom, pan, fit-to-view, and tablet touch support.
- Optional historical source-plan reference overlay, disabled by default.
- Seed entry with explicit blocked-generation reporting.
- JSON and machine-readable report export.
- Runtime integrity checks and SHA-256 baseline fingerprinting.

## 5. Automated validation

The latest map implementation revision passed both checks:
- [Static validator — passed](https://github.com/berfolomew/zombie-hospital/actions/runs/52676356868)
- [Godot 4.8 import, scene launch, and smoke test — passed](https://github.com/berfolomew/zombie-hospital/actions/runs/52676356832)

These runs include the corridor-aligned room positions, wall gaps, Tiled architecture layers, validator additions, and Godot wall rendering. Later commits only refreshed documentation.

## 6. Procedural generation boundary

Procedural population remains intentionally blocked. Canonical profiles contain owner-decision-required nulls for eligibility, population, placement, condition, and relocation. The seed path is a deterministic blocked-baseline path, not meaningful procedural variety.

A future generation milestone requires approved per-object rules for:
- Eligible room types and relative population weights.
- Valid placement zones and positions.
- Condition-state distributions, potentially modified by room type/events.
- Relocation behavior.

Do not invent values or infer eligibility from `home_room`. Preserve the authored baseline exactly.

## 7. Geometry limitations

This is a deliberate game-map layout, not an architectural reconstruction or construction plan. Values marked `abstract_feet` are uncalibrated design units and must not be converted to tactical squares by dividing by two. The validator and graph check establish internal connectivity and data consistency; they do not certify collision safety, tactical pathfinding, physical accessibility, or real-world dimensions.

## 8. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit `.godot/`, generated import cache, temporary exports, or machine-specific absolute paths.
