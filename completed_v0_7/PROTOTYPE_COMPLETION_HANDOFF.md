# Prototype Completion Handoff — Current Status

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 map and furnishing inspection/export prototype. The `main` branch remains untouched.

## 1. Current prototype

The repository now contains a Godot 4.8 scene at `res://completed_v0_7/prototype.tscn` with:

- Three-template selector: clinical/diagnostic, outpatient clinic, and inpatient rehabilitation.
- Authored baseline furnishing rendering and baseline-preserving export.
- Source-plan, room-label, and normalized footprint toggles.
- Room selection and room inventory inspector.
- Mouse-wheel zoom, middle/right-button pan, and Fit Map.
- Seed entry and explicit blocked-generation reporting.
- JSON result and machine-readable report export.
- Runtime integrity validation and SHA-256 baseline fingerprinting.

The source-plan files were found to contain WebP data despite their former `.jpg` extensions. They have been renamed to `.webp`, with references updated in the prototype, floor-template metadata, and TMJ files. The viewer aligns them to the TMJ image-layer origin and preserves the rehabilitation source image's narrower width within the larger map canvas.

## 2. Automated tests already run

GitHub Actions on this branch now runs:

- `completed_v0_7/validate_prototype_data.py` for data, references, baseline, geometry structure, TMJ dimensions, and source image checks.
- Godot 4.8 headless editor import followed by `completed_v0_7/prototype_smoke_test.gd`.

Both workflows have passed. The Godot smoke test verifies scene load, all three templates and images, room selection and inspector updates, zoom/fit reset, repeatable blocked-seed output, baseline immutability, and export creation.

The CI workflow temporarily moves the optional Ziva GDExtension descriptors outside the project because the compiled Ziva binaries are not present in the repository checkout. This is a CI-only adjustment; local Ziva files are not changed.

## 3. Generation boundary

Procedural additions remain intentionally blocked. Canonical profiles still contain owner-decision-required nulls for eligibility, population, placement, condition, and relocation. Do not invent values or infer eligibility from `home_room` affinity. The seed path is a deterministic blocked-baseline path, not meaningful procedural variety.

A future generation milestone requires owner-approved per-object eligibility/population/placement/condition/relocation rules and geometry confidence. Baseline data must remain immutable.

## 4. Geometry warnings retained

Static validation reports:
- 48 duplicate opening records in clinical/diagnostic.
- 67 duplicate opening records in outpatient.
- 56 duplicate opening records in rehabilitation.
- 12 outpatient opening spans extending beyond very short wall segments.

These source geometry records have not been modified. They require owner review and must not be treated as verified door/wall collision geometry. Detailed wall IDs and all 12 outpatient out-of-wall opening records are listed in `GEOMETRY_REVIEW_NOTES.md`.

## 5. Remaining human review

The repository and headless automated checks pass. Remaining work is visual/device review:

- Open the project in Godot 4.8 and inspect all three plans at normal display size.
- Confirm room outlines and normalized footprint overlays are visually legible.
- Confirm the rehabilitation source image's top-left alignment and unused right-side canvas.
- Test usability on the intended physical tablet/device.
- Review the geometry warnings above before relying on doors/walls for placement.

Local commands:

```bash
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

## 6. Git scope

Continue work only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit `.godot/`, generated import cache, temporary exports, or machine-specific absolute paths.

## 7. Owner visual-review follow-up

Based on the first tablet screenshots, this branch now renders authored corridor overlays and doorway markers, separates the clinical delivery/sterile-service room footprints that overlapped, and removes the out-of-place top-right `Two-Patient Room NE2` from rehabilitation together with its 15 baseline furnishings. The revised prototype totals are 94 rooms and 742 baseline instances (clinical 30/221, outpatient 36/222, rehabilitation 28/299).

Still outstanding from the owner's review: trace and add the rooms missing from the three reference plans; complete the outpatient east-side and south-row room reconstruction; and review the corridor/doorway paths against each source plan. Current corridor rectangles are first-pass visual annotations, not certified navigation or collision geometry. Do not treat this branch as final floor-plan acceptance until those remaining items are completed and visually reviewed.

## 8. Second owner-review correction pass

The outpatient east-side room widths were reconstructed, the large south-wing annotation was split into ten individual rooms, and a phantom west-lower annotation was removed. Outpatient is now 44 rooms / 210 baseline instances; new room annotations deliberately have no inferred furnishings. North/south outpatient corridor annotations, additional clinical circulation annotations, and a west rehabilitation connector were added. Rehabilitation east-wing room widths were corrected to the reference-plan bounds. Floor-template metadata now matches 30 / 44 / 28 room annotations. Aggregate baseline: 102 rooms / 730 instances.

The floor plans are not yet accepted as complete. Missing-room identification, full corridor network review, and doorway-by-doorway visual verification remain outstanding. Treat all geometry as approximate first-pass annotations, not collision-safe navigation geometry.
