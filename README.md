# Zombie Hospital — Hospital Map Templates v1

This package contains three first-pass Tiled JSON (`.tmj`) map assets derived from the three floorplan images supplied by the project owner.

## Included templates
1. `map_001_clinical_diagnostic_floor.tmj` — clinical/diagnostic floor.
2. `map_002_outpatient_clinic_floor.tmj` — outpatient clinic floor.
3. `map_003_inpatient_rehabilitation_floor.tmj` — inpatient rehabilitation floor.

## Important fidelity status
These are **reference-backed first-pass conversion assets**, not completed wall-by-wall vector reconstructions.

Each `.tmj` includes:
- A source-image underlay, preserved in `References/`.
- A grid coordinate system (16 source-image pixels per tile).
- An editable object layer containing approximate room bounding-box annotations.
- Room IDs, room-type labels, and metadata.

The floorplan images are retained as visual references so the annotations can be corrected in Tiled. The floor/furniture tile layer is intentionally empty. Walls, exact door openings, windows, corridor polygons, and calibrated physical scale have not yet been traced into game geometry.

Do not treat the approximate room rectangles as collision-ready geometry or final room boundaries. In particular, room labels and source-image linework should be checked before using these as authoritative game assets.

## Open in Tiled
Open any `.tmj` file in Tiled Map Editor. The source drawing is shown as a semi-transparent image layer. The approximate room annotations are in the `Approximate room annotations` object layer. The empty grid layer is reserved for later tracing.

## Suggested next conversion pass
1. Calibrate scale or choose a consistent game-grid scale.
2. Trace external wall and corridor boundaries.
3. Trace each room boundary and doorway as editable geometry.
4. Correct room labels/types and adjacency.
5. Add architectural fixtures and stairs/elevators where shown.
6. Validate room connectivity and map bounds.
7. Only then use the maps as authoritative floor templates for generation.

## Provenance
The three source images were uploaded by the project owner in this conversation. This package does not claim independent verification of the original hospital names, building locations, or drawing publication rights.


## v0.4 tactical-grid note
The project has finalized a **tactical grid** of 2 feet × 2 feet per square for object occupancy and character placement. This scale is independent of the still-unresolved physical calibration of the existing room geometry (`units: abstract_feet` in the `*_geometry.json` files).

Do not convert abstract_feet values by simply dividing by two. Preserve all existing room identities, wall/door/corridor structure, and reference images. Physical room calibration remains a future task; the tactical-grid scale for objects is already defined in the package root documentation and `objects.json` footprints.
