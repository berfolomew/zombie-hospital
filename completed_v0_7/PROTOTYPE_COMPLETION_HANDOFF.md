# Prototype Completion Handoff — Freeform Connected Layout

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## 1. Active layout design

The source plans are no longer geometric constraints. They remain archived as historical references, and the legacy source-image overlay is disabled by default.

All three active floors have been reorganized into a freeform hospital layout:
- Two continuous circulation spines per floor.
- Cross-corridors joining both spines.
- Each room has one dedicated corridor-access door.
- Every door has a matching opening in its room wall.
- An explicit circulation graph records room-to-corridor and corridor-to-corridor links.
- Named clinical waiting/play areas remain open-use spaces attached to the clinical circulation network.

The layout preserves all existing room IDs, room dimensions, room names, and normalized furnishing placements. Rooms are grouped into rows with consistent circulation access. The layout is intended for game-map use, not architectural or construction use.

## 2. Current geometry totals

| Template | Rooms | Room walls | Corridor doors | Corridor/open-use zones | Baseline instances |
|---|---:|---:|---:|---:|---:|
| Clinical and diagnostic | 39 | 156 | 39 | 14 | 221 |
| Outpatient clinic | 44 | 176 | 44 | 11 | 210 |
| Inpatient rehabilitation | 29 | 116 | 29 | 8 | 299 |
| **Total** | **112** | **448** | **112** | **33** | **730** |

The circulation graph contains 145 nodes and 162 edges across the three floors. A separate graph traversal check confirmed every room is reachable from the hallway network on its floor. A door-opening check confirmed every room's access door matches a wall opening.

## 3. Prototype features

The Godot prototype includes:
- Three-floor selection.
- Room and corridor rendering.
- Room labels and selectable room inventory inspector.
- Baseline furnishing footprints and placement-class markers.
- Zoom, pan, fit-to-view, and tablet touch support.
- Optional legacy source-plan reference overlay, disabled by default.
- Seed entry with explicit blocked-generation reporting.
- JSON and machine-readable report export.
- Runtime integrity checks and SHA-256 baseline fingerprinting.

The Tiled files now mirror the freeform room positions, corridor rectangles, wall segments, and door markers. Their legacy source-image layers are hidden.

## 4. Automated validation

Both automated checks passed on the current branch head (`ffe06d6d3470aae4a7ee9394355c0b056162c49a`):
- [Static prototype data validation](https://github.com/berfolomew/zombie-hospital/actions/runs/52675759712)
- [Godot 4.8 import, scene launch, and smoke test](https://github.com/berfolomew/zombie-hospital/actions/runs/52675759794)

Earlier intermediate revisions failed static validation while floor-template and Tiled room coordinates/layers were being synchronized. The current branch-head checks pass.

The separate geometry graph check currently confirms:
- 39/39 clinical rooms reachable.
- 44/44 outpatient rooms reachable.
- 29/29 rehabilitation rooms reachable.
- 112/112 doors matched to wall openings.

## 5. Procedural generation boundary

Procedural population remains intentionally blocked. Canonical profiles contain owner-decision-required nulls for eligibility, population, placement, condition, and relocation. The seed path is a deterministic blocked-baseline path, not meaningful procedural variety.

A future generation milestone requires approved per-object rules for:
- Eligible room types and relative population weights.
- Valid placement zones and positions.
- Condition-state distributions, potentially modified by room type/events.
- Relocation behavior.

Do not invent values or infer eligibility from `home_room` affinity. Preserve the authored baseline exactly.

## 6. Geometry limitations

The new geometry is a deliberate freeform game layout. It is internally connected by design, but it is not a calibrated real-world building plan. Values marked `abstract_feet` are uncalibrated design units and must not be converted to tactical squares by dividing by two. The validator and graph check do not establish collision safety, tactical navigation, physical accessibility, or suitability for real construction.

## 7. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit `.godot/`, generated import cache, temporary exports, or machine-specific absolute paths.
