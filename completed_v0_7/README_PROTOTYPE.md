# Zombie Hospital prototype

## What is in the prototype

Open `res://completed_v0_7/prototype.tscn` or run the project main scene in Godot 4.8.

This is an inspection and baseline-export prototype for three authored hospital floor templates:

- Clinical and diagnostic floor: 30 room annotations, 221 baseline furnishing instances.
- Outpatient clinic floor: 44 room annotations, 210 baseline furnishing instances.
- Inpatient rehabilitation floor: 28 room annotations, 299 baseline furnishing instances.

Aggregate: **102 room annotations and 730 baseline furnishing instances**.

Features include:

- Template selection, source-plan display, room labels, and normalized furnishing-footprint overlays.
- Legacy source references stored as WebP with matching extensions. The viewer aligns them to the TMJ image-layer origin and preserves the rehabilitation plan's narrower image width within the larger canvas.
- Mouse-wheel zoom, middle/right-button panning, click-to-select room, and Fit Map. Touch tap/drag and magnify gestures are supported where the device emits them.
- Responsive map/inspector layout.
- Room inspector showing identity, source room type, furnishing profile, and baseline inventory.
- Baseline-preserving JSON and report export.
- Runtime integrity checks and baseline fingerprinting.

## Controls

- Choose a floor from the template dropdown.
- Select a room by clicking its outline.
- Zoom with the mouse wheel or + / − buttons.
- Pan with the middle or right mouse button.
- Use Fit Map to reset zoom and pan.
- Toggle the legacy source reference, room labels, and object footprints independently.
- Enter an integer seed and choose **Check generation** to see the generation gate.
- Choose **Export JSON + report** to write files under `user://prototype_exports/`.

Footprint overlays visualize authored normalized footprint and rotation fields. They are not calibrated physical dimensions and do not prove collision-free placement. Wall-adjacent and ceiling placements remain marker-only in this view.

## Generation status

**Procedural population is intentionally blocked.** Canonical per-object profiles still contain owner-decision-required nulls for eligibility, population weights, placement zones, condition distributions, and relocation. The prototype accepts a seed and exports a clearly labelled baseline-only or generation-blocked result. It does not invent additions or reinterpret catalogue `home_room` affinity as room eligibility.

The authored baseline is read-only. No baseline item is moved or overwritten to make a layout look cleaner.

## Validation

Run the repository-level static validator:

```bash
python completed_v0_7/validate_prototype_data.py
```

Run the Godot runtime smoke test from the project root after a successful Godot 4.8 editor import:

```bash
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

The smoke test loads the scene, checks all three templates and source images, tests room selection and inspector updates, exercises zoom and fit reset, repeats the blocked seed path, checks baseline immutability, and verifies JSON/report export.

The static validator checks catalogue/profile/component references, unique IDs, baseline counts, room/geometry correspondence, doorway-to-wall-opening correspondence, reciprocal room connections, matching interior-door records, corridor dimensions and corridor/room separation, TMJ dimensions, and source-image references/signatures. These are **internal consistency checks**, not certification of architectural correctness, physical dimensions, or collision safety.

## Source-plan coverage audit

See [`SOURCE_PLAN_COVERAGE_AUDIT.md`](SOURCE_PLAN_COVERAGE_AUDIT.md) for the first direct comparison of all three source drawings with the current geometry. That audit identifies clearly visible missing clinical/diagnostic rooms (including Administration Office 101, Waiting 110–113, Office 701, Ultrasound 603, X-Ray 601, Male Changing 303, Female Changing 301, and Exam 304), plus source labels that remain unresolved. It also records the remaining outpatient circulation checks and the ambiguous rehabilitation “EXPL. RM” label. These are documented gaps, not completed geometry changes.

## Geometry and owner-review status

The current room and circulation annotations are still approximate first-pass traces of the source plans. The second correction pass reconstructed outpatient east-side and south-row room extents, removed a phantom overlapping annotation, added circulation annotations, corrected rehabilitation east-wing bounds, and removed the previously overextended top-right rehabilitation room. New outpatient room annotations were not assigned invented baseline furnishings.

The validator currently passes with no geometry warnings, but that does not establish that every visible room has been traced or that corridor routes are architecturally complete. The source plans still require a human visual review for missing spaces, room boundaries, circulation continuity, and doorway placement. Headless CI is not a substitute for visual inspection or physical-device usability testing.

## Owner-approved generation work still required

Before procedural furnishing can be enabled, approve per-object rules for:
1. Eligible room types and relative population weights.
2. Valid placement zones and positions.
3. Condition-state distributions, with room/event modifiers where applicable.
4. Relocation behavior.

Do not substitute generic defaults or infer eligibility from `home_room`. Preserve the authored baseline exactly.
