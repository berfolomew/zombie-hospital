# Prototype implementation status — repository-side build pass

## Repository-side implementation completed

- Removed the unsupported provisional population algorithm; unresolved canonical generation values remain null and are not guessed.
- The prototype displays and exports fixed authored baselines; random map generation and random object spawning are not part of the system.
- Added complete-manifest SHA-256 fingerprinting and deep snapshot checks.
- Expanded baseline validation to cover IDs, catalogue references, normalized anchors, finite rotations, positive normalized footprints, placement classes, room/geometry correspondence, per-template totals, and aggregate totals.
- Expanded the map viewer with zoom, pan, fit-to-view, room selection, touch tap/drag/magnify handling, source-plan toggle, room labels, and normalized rotated footprint overlays.
- Added responsive side-by-side/stacked layout switching for wide and narrow viewports.
- Added a room inspector that reports the selected room's source classification, furnishing profile, and baseline inventory.
- Improved export error handling and made the result/report writes explicit and independently checked.
- Added a reusable Python static validator for JSON, baseline, cross-reference, geometry structure, TMJ layer dimensions, and image-layer file references.
- Added GitHub Actions workflows for static data validation and Godot 4.8 headless import/smoke testing.
- Added a Godot runtime smoke-test script for scene loading, all three templates, source-image loading, room selection, inspector updates, zoom/fit, blocked-seed repeatability, baseline immutability, and export verification.
- Corrected the source-plan file extensions: the three binary assets contain WebP data, not JPEG data. Renamed them to `.webp` and updated the prototype, floor-template metadata, and TMJ references.
- Changed the viewer to preserve the TMJ image-layer top-left origin and 16-pixel-per-map-unit visual alignment, leaving the rehabilitation map's unused right-side canvas visible rather than centering or stretching its narrower source plan.

## Verified by GitHub Actions

**Static data validation: PASS**

- 130 catalogue objects.
- 40 components.
- Map-wide free-placement policy is stored separately; no generation profiles are used.
- 95 rooms and 757 baseline instances.
- Clinical/diagnostic: 30 rooms / 221 instances.
- Outpatient: 36 rooms / 222 instances.
- Rehabilitation: 29 rooms / 314 instances.
- All three TMJ files parse; tile-layer dimensions match their map dimensions; source-image references and WebP signatures are valid.

The validator also reports retained source-geometry warnings: 48 duplicate opening records in clinical/diagnostic, 67 in outpatient, and 56 in rehabilitation; outpatient additionally has 12 opening spans extending beyond very short wall segments. These source geometry records were not modified because geometry preservation is required.

**Godot 4.8 headless import and smoke test: PASS**

The smoke test confirmed all three source images load, all three template counts, programmatic room selection and inspector updates, zoom and fit reset, repeatable blocked-seed output, baseline immutability, and result/report export.

The optional Ziva extension descriptors are temporarily moved aside only in CI because their compiled binaries are not present in the repository checkout. The user's local Ziva environment is not modified by this workflow.

## Still requires human/local Godot inspection

- Visually inspect the rendered room outlines and normalized footprint overlays at normal display sizes.
- Verify source-plan alignment against the original floor-plan references, especially the rehabilitation plan's unused right-side canvas.
- Check usability on the intended physical tablet or device.
- Confirm the exported files in the user's local Godot user-data directory if local file access is needed.

The headless tests establish that the scene imports, runs, loads the source images, and passes the scripted checks. They do not establish visual quality or physical-device usability.

## Map alteration boundary

The project contains fixed authored maps and fixed initial object inventories. No random map generation, room generation, random room population, or random object spawning is permitted. Future randomization may only change/rearrange instances already present in the selected map. Every catalogue object is eligible for every map square; room and zone identity never restrict placement.

## Acceptance status

**Repository implementation and automated headless checks pass; human visual/device review remains.** No changes were made to `main`.

## Owner screenshot follow-up

Implemented in the current review branch: corridor and doorway visualization in the prototype; no-overlap correction for the clinical delivery/sterile-service room group; removal of the top-right rehabilitation `Two-Patient Room NE2` annotation and its 15 baseline furnishing instances. Current totals: 94 rooms / 742 instances. Remaining: source-traced missing room annotations across the three floors, outpatient east-side/south-row geometry reconstruction, and owner visual review of all circulation/doorway placements. Current corridors are visual annotations only and do not certify pathfinding or collision safety.

## Second owner-review correction pass

- Reconstructed the outpatient east-side rooms that had collapsed to near-zero width.
- Replaced the single oversized south outpatient room with ten separate source-plan room annotations and removed one phantom overlapping west-lower annotation.
- Preserved existing furnishing inventories only where the prior room remained; new room annotations have empty baseline inventories rather than invented furniture. Outpatient now has 44 rooms / 210 instances.
- Added north and south outpatient corridor annotations; expanded clinical north/central/lower circulation and rehabilitation west connector annotations.
- Corrected rehabilitation east-wing room widths and synchronized the floor-template metadata.

Current aggregate prototype baseline: 102 rooms / 730 instances (clinical 30/221, outpatient 44/210, rehabilitation 28/299). Remaining work: compare every room and corridor against the reference plans, identify any additional omitted rooms, and verify each doorway/corridor connection visually. Geometry remains approximate and not collision-certified.
