# Change report — v0.6 source to v0.7 review package

## Package strategy

Non-destructive separate directory `completed_v0_7/`. Root source files were not edited. Thirty-two source data/document/reference/asset files were copied into the package; package documentation and manifest are additional v0.7 material. Original source ZIP was not found in the project inventory and was not modified or recreated.

## New/updated specifications

- Added `OBJECT_GENERATION_SPEC.md`: distinct population, placement, condition, pose, relocation stages; per-object profile contract; deterministic stage-specific seed streams; modifier normalization; mounted/architectural semantics; fail-closed treatment for unapproved numbers.
- Added `DATA_SCHEMA_REFERENCE.md`, `VALIDATION_REPORT.md`, and this report.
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