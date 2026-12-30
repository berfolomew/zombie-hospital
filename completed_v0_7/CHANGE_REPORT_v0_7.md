# Change report — v0.6 source to v0.7 review package

## Package strategy

Non-destructive separate directory `completed_v0_7/`. Root source files were not edited. The earlier report stated that 32 source files were copied, while `PACKAGE_MANIFEST.json` stated 37. Those claims conflict and neither is currently verified. The manifest now marks the count as unreconciled rather than presenting either number as fact. A recursive inventory and exact reconciliation remain outstanding. Original source ZIP was not found in the project inventory and was not modified or recreated.

## New/updated specifications

- Added `OBJECT_GENERATION_SPEC.md`: distinct population, placement, condition, pose, relocation stages; per-object profile contract; deterministic stage-specific seed streams; modifier normalization; mounted/architectural semantics; fail-closed treatment for unapproved numbers.
- Added `DATA_SCHEMA_REFERENCE.md`, `VALIDATION_REPORT.md`, this report, and `object_generation_profiles.json` containing one explicit profile placeholder for each of the 130 catalogue IDs.
- Added package-local README and updated generator/footprint/component documentation to align with preservation and uncertainty rules.
- Retained the implementation hold.

## Data changes

No source catalogue, component library, manifest, baseline, geometry, map, or image data was changed. Inherited v0.6 randomizer numeric values are preserved only as historical source data and explicitly not approved as v0.7 defaults. No invented per-object probabilities were written because that would fabricate owner decisions.

## Preservation assertions (not yet machine-proven)

Existing documented counts remain 130 objects, 757 baseline instances, 95 rooms, and floor counts 30/36/29. Source copies are byte-for-byte copied by shell `cp`; no content transformation was applied to those copied files. Automated hash comparison/count reconciliation is still required for formal acceptance.

## Remaining owner decisions

1. Approve or author per-object room eligibility, spawn weights and quantity ranges.
2. Approve object placement zones, constraints, and required geometry confidence per profile.
3. Approve per-object condition and displaced-pose distributions, room/event modifiers, and events.
4. Approve movable-floor and mounted relocation numeric probabilities/destination policy; mounted must be lower. Confirm fixed floor/building systems stay fixed.
5. Resolve room-type authority when manifest source type is `unclassified` but furnishing profile is classified.
6. Calibrate geometry or explicitly accept approximate geometry limits; resolve source/index asset paths.
7. Confirm whether/where the v0.6 ZIP must be included, because it was absent from the inventoried directory.

## Verification status

JSON parsing, schema tests, exact preservation hashes/counts, visual image inspection, and automated cross-file tests were not available/executed in this environment. See `VALIDATION_REPORT.md`. This is a specification-complete proposal for review, not an accepted or runtime-ready package.

## Repair pass — 2026-12-29

- Replaced the package README, which contained unrelated Ziva product marketing/install instructions, with a Zombie Hospital project README.
- Added `object_generation_profiles.json`: 130 profile records, each keyed to a catalogue object ID. Catalogue-derived name, home-room affinity, placement classification, floor occupancy, footprint dimensions, and footprint status are copied where present. Eligibility, population, placement constraints, condition distributions, and relocation parameters remain explicitly unresolved/null; no owner decisions were fabricated.
- Updated `PACKAGE_MANIFEST.json` to register the profile file and mark the conflicting source-file counts and total package count as unverified.
- These documentation/data-structure repairs do not constitute automated JSON/TMJ validation, exact package inventory reconciliation, baseline verification, or runtime acceptance.


## Limited prototype build — 2026-12-30

A limited Godot 4.8 map/furnishing inspection and baseline-export prototype was added on `repair-v0-7-foundation`. It does not change the canonical generation profile nulls or claim to implement procedural population.

- Added a three-template viewer, source-plan display, room selection and inventory inspector, normalized footprint overlays, zoom/pan/fit, touch input, and responsive layout.
- Added baseline integrity checks and JSON/report export with explicit blocked-generation status.
- Corrected the source-plan file extensions from `.jpg` to `.webp` because the stored image bytes were WebP data; updated prototype, floor-template, template-index, and TMJ references.
- Added Python static validation and Godot 4.8 headless CI workflows. Both have passed.
- Added `GEOMETRY_REVIEW_NOTES.md` documenting duplicate opening records and 12 outpatient opening spans extending beyond short wall segments. Source geometry was preserved unchanged.

The current prototype is a verified baseline inspection/export tool, not an accepted procedural generator. Human visual/device review and owner decisions on generation rules remain outstanding.
