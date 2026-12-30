# Prototype Completion Handoff — Current Status

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## 1. Current prototype

The project contains `res://completed_v0_7/prototype.tscn` with:

- Clinical/diagnostic, outpatient clinic, and inpatient rehabilitation template selection.
- Authored baseline furnishing rendering and baseline-preserving export.
- Source-plan, room-label, and normalized-footprint toggles.
- Room selection and room inventory inspector.
- Mouse/touch map navigation and Fit Map.
- Seed entry with explicit blocked-generation reporting.
- JSON result and machine-readable report export.
- Runtime integrity validation and SHA-256 baseline fingerprinting.

Source-plan files were found to contain WebP data despite their former `.jpg` extensions. They were renamed to `.webp`, with references updated in the prototype, floor-template metadata, and TMJ files. The viewer aligns them to the TMJ image-layer origin and preserves the rehabilitation source image's narrower width within the larger map canvas.

## 2. Current authored data totals

| Template | Room annotations | Baseline instances |
|---|---:|---:|
| Clinical and diagnostic | 39 | 221 |
| Outpatient clinic | 44 | 210 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **112** | **730** |

These are counts of current annotations and baseline records, not a claim that every room in the source drawings has been captured.

## 3. Automated validation

The static validator currently passes on the branch head and checks:

- Catalogue/profile/component references and unique IDs.
- Baseline counts, normalized anchors, footprints, and rotations.
- Manifest-to-geometry room correspondence.
- Wall/door records, doorway-to-wall-opening correspondence, and interior connection reciprocity/door coverage.
- Corridor dimensions and corridor/room separation.
- TMJ dimensions and source-image paths/signatures.

The current static validation run is successful:
https://github.com/berfolomew/zombie-hospital/actions/runs/52673055266

The Godot 4.8 headless workflow has passed on the preceding geometry-change revision:
https://github.com/berfolomew/zombie-hospital/actions/runs/52671972874

The latest Godot smoke test passed after the rehabilitation room-count update. The clinical coverage pass has since changed the clinical geometry, template, manifest, Tiled annotations, and prototype expected counts; CI must be rerun on that exact revision before owner testing.

CI temporarily moves optional Ziva GDExtension descriptors outside the project because compiled Ziva binaries are not present in the checkout. This is a CI-only adjustment.

## 4. Generation boundary

Procedural additions remain intentionally blocked. Canonical profiles contain owner-decision-required nulls for eligibility, population, placement, condition, and relocation. The seed path is a deterministic blocked-baseline path, not meaningful procedural variety.

A future generation milestone requires owner-approved per-object rules for:
- Eligible room types and relative population weights.
- Valid placement zones and positions.
- Condition-state distributions, potentially modified by room type/events.
- Relocation behavior.

Do not invent values or infer eligibility from `home_room` affinity. Preserve baseline data exactly.

## 5. Geometry status and limitations

The second correction pass reconstructed outpatient east-side and south-row room extents, removed a phantom overlapping annotation, added circulation annotations, corrected rehabilitation east-wing bounds, and removed the previously overextended top-right rehabilitation room. New outpatient room annotations were not assigned invented baseline furnishings.

The current static validator reports no geometry warnings. This means the checked records are internally consistent; it does **not** prove complete source-plan coverage, accurate architectural tracing, complete navigable corridors, physical dimensions, or collision safety. Room/corridor annotations remain approximate and need visual owner review against all three source images.

## 6. Source-plan coverage audit

A first direct visual comparison is recorded in [`SOURCE_PLAN_COVERAGE_AUDIT.md`](SOURCE_PLAN_COVERAGE_AUDIT.md). It identifies clearly visible but currently unannotated clinical/diagnostic spaces, including Administration Office 101, Waiting 110–113, Office 701, Ultrasound 603, X-Ray 601, Male Changing 303, Female Changing 301, and Exam 304. It also records unresolved source labels. The rehabilitation “EXPL. RM” enclosure and nine additional clinical room labels have approximate geometry and synchronized template/Tiled records. Four waiting/play areas are represented as open-use zones. New rooms remain unclassified, have no baseline furnishings, and need visual verification of boundaries and access.

## 7. Remaining owner review

Before treating the floor plans as accepted, inspect all three source plans in Godot and verify (especially the newly approximate clinical enclosures and waiting/play zones):
- Every visible room/space intended for the prototype is represented.
- Room outlines follow the source plan and do not overlap or drift into adjacent rooms.
- Hallways and open circulation areas connect the intended spaces.
- Doorway markers correspond to visible openings and sensible room connections.
- The rehabilitation image alignment and unused right-side canvas are preserved.
- Controls and inspector remain usable on the intended physical tablet/device.

The validator and headless test do not replace this visual/device review.

## 8. Git scope

Continue only on `repair-v0-7-foundation`. Do not merge, rebase onto, or push changes to `main` without explicit owner approval. Do not commit `.godot/`, generated import cache, temporary exports, or machine-specific absolute paths.
