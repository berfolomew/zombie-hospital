# Data schema reference — v0.7

## Core relationships

`room_furnishing_manifest.json` → `objects.json` by object ID; manifest floor/template and room IDs → matching geometry `template_id` and room IDs; each object's component IDs → `component_library.json`; template index and floor template records cross-reference TMJ/source assets. Baseline profiles are reference inventories, not substitutes for the authored manifest.

## Key fields

- Object: stable `id`, name/category/home-room/source description, `component_parts`, `component_ids`, positive integer `grid_width`/`grid_depth`, `footprint_status`, `placement_type`, original `floor_occupancy`, and assumption/rationale.
- Baseline record: unique instance identifier, catalogue ID, room, normalized room-local position and rotation. Values remain authored and immutable.
- Geometry: template ID, units `abstract_feet`, rooms and current architectural relationships. Calibration is unresolved.
- Generation: object-keyed profile schema and modifier contract in `OBJECT_GENERATION_SPEC.md`; unknown numeric values are null, not implicit defaults.

The raw v0.6 files retain their original schema versions. Do not infer that copying them into a v0.7 directory silently migrates their schemas. Any future structural migration requires a versioned schema change and validator.