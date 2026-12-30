# Zombie Hospital — freeform connected-map prototype

## What is in the prototype

Open `res://completed_v0_7/prototype.tscn` or run the project main scene in Godot 4.8.

The prototype contains three freeform hospital floors:

| Floor | Rooms | Baseline furnishing instances | Corridor zones |
|---|---:|---:|---:|
| Clinical and diagnostic | 39 | 221 | 14 |
| Outpatient clinic | 44 | 210 | 11 |
| Inpatient rehabilitation | 29 | 299 | 8 |
| **Total** | **112** | **730** | **33** |

The source plans are retained only as historical references. The active map is not constrained by them, and the legacy image overlay is disabled by default.

## Layout and display features

- Two continuous circulation spines on each floor, joined by cross-corridors.
- Every room is bottom-aligned to its row's corridor and has a dedicated door directly onto that corridor.
- Four walls per room, with an actual opening at each access door.
- Connected clinical waiting/play open-use areas.
- Tiled files contain separate room, corridor, wall-segment, and door layers. Wall segments stop at door openings rather than drawing through them.
- The Godot viewer renders corridors beneath rooms, draws wall segments with clear gaps, and marks each door.
- Room labels, baseline furnishing footprints, and placement-class markers.
- Floor selection, room inventory inspector, zoom, pan, fit-to-view, and tablet touch support.
- Optional historical source-plan overlay, disabled by default.
- Seed entry with explicit blocked-generation reporting.
- Baseline-preserving JSON and machine-readable report export.

## Controls

- Choose a floor from the template dropdown.
- Select a room by clicking/tapping its outline.
- Zoom with the mouse wheel or + / − buttons.
- Pan with the middle/right mouse button or touch drag.
- Use Fit Map to reset zoom and pan.
- Toggle the historical source reference, room labels, and object footprints independently.
- Enter an integer seed and choose **Check generation** to see the generation gate.
- Choose **Export JSON + report** to write files under `user://prototype_exports/`.

Footprint overlays visualize authored normalized footprint and rotation fields. They are not calibrated physical dimensions and do not prove collision-free placement. Wall-adjacent and ceiling placements remain marker-only in this view.

## Generation status

**Procedural population is intentionally blocked.** Canonical per-object profiles still contain owner-decision-required nulls for eligibility, population weights, placement zones, condition distributions, and relocation. The prototype accepts a seed and exports a clearly labelled baseline-only or generation-blocked result. It does not invent additions or reinterpret catalogue `home_room` affinity as room eligibility.

The authored furnishing baseline is read-only. No baseline item is moved or overwritten to make the freeform map layout.

## Validation

Run the repository-level static validator:

```bash
python completed_v0_7/validate_prototype_data.py
```

Run the Godot runtime smoke test from the project root after a successful Godot 4.8 editor import:

```bash
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

The static validator checks catalogue/profile/component references, unique IDs, baseline counts, room/geometry correspondence, each room's corridor-facing door and wall opening, direct door-to-corridor access, graph connectivity, Tiled room/corridor/wall/door layer counts, floor dimensions, and source-image references/signatures. The Godot smoke test checks project import, scene launch, map selection, responsive layout, zoom/fit, blocked generation, baseline immutability, and export.

These checks establish internal consistency and runtime operation. They do not certify tactical pathfinding, collision safety, real-world accessibility, or architectural/construction suitability.

## Geometry limitations

The active geometry is a deliberate game-map layout, not a reconstruction of the source plans. Values marked `abstract_feet` are uncalibrated design units; do not convert them into tactical squares by dividing by two. All room IDs, room dimensions, and normalized furnishing placements are preserved. No physical-scale or collision claims should be inferred.

## Owner-approved generation work still required

Before procedural furnishing can be enabled, approve per-object rules for:
1. Eligible room types and relative population weights.
2. Valid placement zones and positions.
3. Condition-state distributions, with room/event modifiers where applicable.
4. Relocation behavior.

Do not substitute generic defaults or infer eligibility from `home_room`. Preserve the authored baseline exactly.
