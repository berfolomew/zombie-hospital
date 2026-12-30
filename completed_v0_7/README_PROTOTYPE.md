# Zombie Hospital prototype

## What is in the prototype

Open `res://completed_v0_7/prototype.tscn` or run the project main scene in Godot 4.8.

The prototype is an inspection and baseline-export tool for the three authored floor templates. It now includes:

- A template selector for clinical/diagnostic, outpatient, and inpatient rehabilitation floors.
- Source-plan display toggle, room-label toggle, and normalized furnishing-footprint toggle. Source plans are stored as WebP images with matching `.webp` extensions; the viewer aligns them to the TMJ image-layer origin and preserves the rehabilitation plan's unused right-side canvas instead of centering or stretching the image.
- Mouse-wheel zoom, middle/right-button drag panning, click-to-select room, and a Fit Map control. Touch users can tap to select, drag to pan, and use magnify gestures where the device emits them. The map and inspector switch between side-by-side and stacked layouts based on viewport width.
- A room inspector showing room identity, source room type, furnishing profile, and the room's baseline object inventory.
- Authored baseline display and baseline-preserving JSON/report export.
- Runtime integrity validation for catalogue/profile/component references, room correspondence, unique IDs, normalized anchors, rotations, footprints, and baseline counts.

## Controls

- **Select a floor** with the template dropdown.
- **Select a room** by clicking its room outline.
- **Zoom** with the mouse wheel or the + / − buttons.
- **Pan** by dragging with the middle or right mouse button.
- **Fit Map** resets zoom and pan.
- Toggle source plan, room labels, and object footprints independently.
- Enter an integer seed and choose **Check generation** to see the current generation gate.
- Choose **Export JSON + report** to write files under `user://prototype_exports/`.

The footprint overlays are a visualization of the authored normalized footprint and rotation fields. They are not calibrated physical dimensions and do not prove collision-free placement. Wall-adjacent and ceiling placements remain marker-only in this view.

## Generation status

**Procedural population is intentionally blocked.** Canonical per-object profiles still contain owner-decision-required nulls for eligibility, population weights, placement zones, condition distributions, and relocation. The prototype accepts a seed and exports a clearly labelled baseline-only or generation-blocked result. It does not invent additions or reinterpret catalogue `home_room` affinity as room eligibility.

The authored baseline is read-only in the prototype. No baseline item is moved or overwritten to make a layout look cleaner.

## Validation

Run the repository-level static validator:

```bash
python completed_v0_7/validate_prototype_data.py
```

Run the Godot runtime smoke test from the project root after a successful Godot 4.8 editor import:

```bash
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

The smoke test loads the scene, checks all three templates and source images, tests room selection and inspector updates, exercises zoom and fit reset, repeats the blocked seed path, checks baseline immutability, and verifies JSON/report export. It has passed in the Godot 4.8 headless CI workflow.

The Python static validator runs automatically in GitHub Actions when relevant data files change. The repository also has a Godot 4.8 headless CI workflow that imports the project and runs the smoke test. The source geometry validator currently warns about duplicate wall-opening records in all three maps and 12 outpatient opening spans that extend beyond very short wall segments; those source records remain unchanged pending owner review; see `GEOMETRY_REVIEW_NOTES.md` for the affected wall IDs. Headless success is not a substitute for human visual inspection or physical-device usability testing.

## Visual review follow-up

The current review pass adds visible circulation-corridor overlays and doorway markers sourced from each geometry file. The clinical/diagnostic delivery and sterile-service rooms have been separated so their room footprints no longer overlap. The top-right `Two-Patient Room NE2` annotation was removed from the rehabilitation geometry and its 15 baseline instances were removed from the prototype manifest; rehabilitation now has 28 rooms and 299 baseline instances. The updated overall prototype baseline is 94 rooms and 742 instances.

This is not yet a complete floor-plan trace. Several source-plan rooms still need annotation, and the outpatient east-side/south-row geometry needs a dedicated reconstruction against its source image before that floor should be considered complete. Corridor overlays are visual circulation annotations; doorway markers show authored opening coordinates, not validated door-swing/collision geometry.

## Second owner-review correction pass

The outpatient geometry has been reconstructed in the east wing and south row: the collapsed east-side room widths were replaced with individual room extents, the single oversized south-room rectangle was split into ten separately named room annotations, and the phantom overlapping west-lower annotation was removed. Nine of the new south-row rooms have no baseline furnishings assigned; the prototype deliberately does not invent those inventories. The outpatient template now contains 44 room annotations and 210 baseline furnishing instances. A continuous north-side and south-side public corridor annotation was added.

The clinical/diagnostic map gained additional north, central diagnostic, and lower entrance circulation annotations. Rehabilitation gained a west-side connector and corrected right-wing room widths to stay within the source-plan bounds. Floor-template metadata was synchronized to 30 / 44 / 28 room annotations. Current prototype totals are 102 rooms and 730 baseline instances. These are still approximate first-pass room/corridor annotations; missing room identification and doorway-by-doorway visual verification remain open tasks.
