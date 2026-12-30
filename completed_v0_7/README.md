# Zombie Hospital — v0.7 Data Foundation and Prototype

## Purpose

This directory contains the v0.7 data foundation, its generation specifications, and a limited Godot 4.8 map/furnishing inspection prototype. The prototype is **not** a completed procedural generator, playable game, or owner-approved set of generation parameters.

## Project foundation

The package includes a hospital object catalogue, component classifications, authored room-furnishing baseline, floor/room geometry, floor templates, and map/reference assets.

The generation design separates four operations:

1. **Population** — whether and how many additional instances of an object may be generated in a room.
2. **Placement** — legal zones, anchors, rotations, footprints, and spatial constraints.
3. **Condition and pose** — object-specific physical condition and displaced-pose distributions.
4. **Relocation** — movement of existing instances, with distinct rules for freestanding, mounted, built-in, and architectural objects.

The authored baseline is distinct from generated population and must remain unchanged.

## Prototype

Open `res://completed_v0_7/prototype.tscn` in Godot 4.8 or run the project main scene. The prototype displays all three freeform connected hospital layouts, room outlines, normalized furnishing footprints, and a selectable room inventory inspector. Legacy source-plan references are optional overlays and are disabled by default because the new game layouts are no longer constrained by those plans. It supports zoom, pan, fit-to-view, tablet touch input, responsive layout, seed entry, and JSON/report export.

The original source-plan files are retained as historical references. Their Tiled image layers are hidden, and the prototype's legacy source-plan overlay is disabled by default. The active map geometry is the freeform connected layout.

See:
- `README_PROTOTYPE.md` — prototype controls and usage.
- `PROTOTYPE_IMPLEMENTATION_STATUS.md` — implementation and automated test status.
- `PROTOTYPE_COMPLETION_HANDOFF.md` — current handoff and remaining human review.
- `GEOMETRY_REVIEW_NOTES.md` — retained wall-opening anomalies requiring owner review.
- `prototype_smoke_test.gd` — Godot runtime smoke test.
- `validate_prototype_data.py` — static source-data validator.

## Current verified facts

- Catalogue: 130 objects.
- Component library: 40 records.
- Generation profiles: 130 records, one per catalogue object.
- Authored furnishing baseline: 730 instances across 112 room annotations.
- Freeform circulation: 448 room-wall segments, 112 dedicated corridor doors, and 33 connected corridor/open-use zones.
- Explicit circulation graph: 145 nodes and 162 links; every room is reachable from its floor's hallway network.
- Template totals: clinical/diagnostic 39 rooms / 221 instances; outpatient 44 rooms / 210 instances; rehabilitation 29 rooms / 299 instances.

GitHub Actions on `repair-v0-7-foundation` has passed both the static data validator and Godot 4.8 headless scene/import smoke tests. See the status and validation reports for exact scope.

## Generation and geometry limitations

**Procedural population remains intentionally blocked.** Room eligibility, spawn weights, quantities, legal placement zones, condition distributions, modifiers, and relocation parameters remain owner decisions where not established by authoritative source data. Null fields intentionally block unsupported generation. No defaults may be fabricated.

Geometry values marked `abstract_feet` are uncalibrated design units and must not be converted to tactical squares by dividing by two. The validator checks data integrity and geometry references, but does not establish architectural correctness. The source-plan geometry has been superseded by a freeform game-layout design. Each room has a dedicated corridor door, and each floor has two continuous circulation spines joined by cross-corridors. The layout is a gameplay map, not a construction document.

## Preservation

Work remains on `repair-v0-7-foundation`. Do not merge or copy changes to `main` without explicit owner approval. Do not overwrite the authored baseline, catalogue, component mappings, room IDs, or source geometry. Do not commit generated `.godot/` cache or temporary exports.
