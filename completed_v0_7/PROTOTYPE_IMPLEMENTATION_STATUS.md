# Prototype implementation status — repository-side build pass

## Repository-side implementation completed

- Removed the unsupported provisional population algorithm; unresolved canonical generation values remain null and are not guessed.
- Generation is explicitly blocked and preserves the authored baseline.
- Added complete-manifest SHA-256 fingerprinting and deep snapshot checks.
- Expanded baseline validation to cover IDs, catalogue references, normalized anchors, finite rotations, positive normalized footprints, placement classes, room/geometry correspondence, per-template totals, and aggregate totals.
- Expanded the map viewer with zoom, pan, fit-to-view, room selection, source-plan toggle, room labels, and normalized rotated footprint overlays.
- Added a room inspector that reports the selected room's source classification, furnishing profile, and baseline inventory.
- Improved export error handling and made the result/report writes explicit and independently checked.
- Added a reusable Python static validator for JSON, baseline, cross-reference, TMJ layer dimensions, and image-layer file references.
- Added a GitHub Actions workflow for the static validator.
- Added a Godot runtime smoke-test script for scene loading, all three templates, blocked-seed repeatability, baseline immutability, and export verification.\n- Corrected the source-plan file extensions: the three binary assets contain WebP data, not JPEG data. Renamed them to `.webp` and updated the prototype, floor-template metadata, and TMJ references.\n- Changed the viewer to preserve the TMJ image-layer top-left origin and 16-pixel-per-map-unit visual alignment, leaving the rehabilitation map's right-side unused canvas visible rather than centering or stretching its narrower source plan.

## Verified outside Godot

The GitHub Actions run for the static validator completed successfully. It also reports retained source-geometry warnings: 48 duplicate opening records in clinical/diagnostic, 67 in outpatient, and 56 in rehabilitation; outpatient additionally has 12 opening spans extending beyond very short wall segments. These source geometry records were not modified because geometry preservation is required.\n\nThe Godot 4.8 headless editor import and prototype smoke test also completed successfully. The smoke test confirmed all three source images load, all three template counts, programmatic room selection/inspector updates, zoom and fit reset, repeatable blocked-seed output, baseline immutability, and result/report export. The optional Ziva extension descriptors are temporarily disabled only in CI because their compiled binaries are not in the repository checkout.\n\nThe GitHub Actions run for the static validator completed successfully:

- 130 catalogue objects.
- 40 components.
- 130 generation profiles with exact catalogue ID correspondence.
- 95 rooms and 757 baseline instances.
- Clinical/diagnostic: 30 rooms / 221 instances.
- Outpatient: 36 rooms / 222 instances.
- Rehabilitation: 29 rooms / 314 instances.
- All three TMJ files parse; tile-layer dimensions match their map dimensions; image-layer references resolve to files in the package.

The run reported **PASS**. This validates source-data structure only.

## Still requires Godot 4.8

- Parse/import the edited GDScript and scene in the actual Godot editor.
- Run `prototype_smoke_test.gd`.
- Confirm the interactive map controls, room selection, and footprint rendering visually.
- Confirm the three JPEGs load correctly and visually align with the geometry.
- Verify export files in the actual Godot user data directory.
- Inspect the rehabilitation source-image/canvas alignment in Godot or Tiled.

## Generation boundary

The prototype is not yet an automatic procedural map generator. Population, placement, condition, pose, and relocation remain blocked pending approved rules and sufficient geometry. The current seed path is deliberately a repeatable blocked-baseline path, not a claim of meaningful procedural variety.

## Acceptance status

**Repository-side work substantially expanded; Godot runtime acceptance pending.** Static CI passing does not establish that the scene parses or launches in Godot. No changes were made to `main`.
