# v0.7 Independent Repository Audit — Pass 01

**Audit date:** 2026-12-29  
**Audited branch:** `repair-v0-7-foundation`  
**Audited branch head before this report:** `a2da8ee0379256814a696eb7824d87f855a63574`  
**Comparison baseline:** `main`  
**Scope:** Repository-hosted data and Git object checks only. This is not a Godot runtime acceptance report.

## 1. Executive result

The first independent repository audit completed successfully for the checks listed below.

- All **17 JSON/TMJ files** under `completed_v0_7/` parsed as valid JSON.
- The object catalogue contains **130 objects** with no duplicate IDs.
- The generation-profile file contains **130 profiles**, with an exact one-to-one ID match to the object catalogue.
- All catalogue component references resolve to the 40-entry component library.
- The random placer configuration contains profiles for all 130 catalogue objects, with no missing or extra object IDs.
- The three room furnishing manifests contain **95 rooms** and **757 furnishing instances** in total. Every declared per-room object count matches its actual object list.
- All furnishing object references resolve to catalogue IDs; all furnishing room IDs resolve to geometry room IDs.
- Geometry room, wall, door, and connection references passed the reference checks described below.
- Git blob comparisons confirm 23 package files are byte-identical to their same-path `main` counterparts.

**Overall status: PARTIAL PASS — NOT ACCEPTED.** This audit establishes useful data-integrity results, but it does not validate all runtime behavior, asset loading, placement geometry, or owner-defined generation rules.

## 2. JSON/TMJ parsing

The following 17 files parsed successfully:

- `PACKAGE_MANIFEST.json`
- `baseline_furnishing.json`
- `component_library.json`
- `floor_templates.json`
- `manifest.json`
- All three `.tmj` floor maps
- All three `*_geometry.json` files
- `object_generation_profiles.json`
- `objects.json`
- `random_placer_config.json`
- `room_furnishing_manifest.json`
- `template_index.json`
- `validation_rules.json`

This proves JSON syntax validity only. It does not prove that Godot or Tiled can load every asset or that the files satisfy every intended semantic constraint.

## 3. Catalogue and component references

| Check | Result |
|---|---:|
| Catalogue objects | 130 |
| Duplicate catalogue IDs | 0 |
| Component library entries | 40 |
| Unresolved catalogue component references | 0 |
| Generation profiles | 130 |
| Missing profile IDs | 0 |
| Extra profile IDs | 0 |
| Duplicate profile IDs | 0 |
| Random-placer object profiles | 130 |
| Missing random-placer object profiles | 0 |
| Extra random-placer object profiles | 0 |

The profile-to-catalogue check is exact by ID. It does not approve any unresolved spawn, eligibility, placement, condition, or relocation values.

## 4. Floor and furnishing reconciliation

| Floor template | Rooms | Furnishing instances | Declared object-count sum |
|---|---:|---:|---:|
| Clinical and Diagnostic | 30 | 221 | 221 |
| Outpatient Clinic | 36 | 222 | 222 |
| Inpatient Rehabilitation | 29 | 314 | 314 |
| **Total** | **95** | **757** | **757** |

Additional checks:

- No duplicate furnishing instance IDs were found within the audited manifests.
- No furnishing object IDs were missing from the 130-object catalogue.
- No furnishing room IDs were missing from the three geometry files.
- Every room's `object_count` matched the length of that room's `objects` array.

### Warning: unclassified room types

All **95** furnishing-manifest room records currently have `source_room_type: "unclassified"`. Their `furnishing_profile_id` values are populated, and their room IDs resolve, but the source-room-type field has not been reconciled to the room types in the floor-template/geometry data.

This is a data-classification issue to investigate. It should not be auto-corrected by guessing; the intended mapping needs to be established from the authoritative room data.

## 5. Geometry reference checks

| Geometry file | Rooms | Walls | Doors |
|---|---:|---:|---:|
| Clinical and Diagnostic | 30 | 120 | 73 |
| Outpatient Clinic | 36 | 144 | 92 |
| Inpatient Rehabilitation | 29 | 116 | 75 |

For all three geometry files:

- Room IDs were unique.
- Every wall's `room_id` resolved to a room.
- Every non-null door endpoint (`room_a`, `room_b`) resolved to a room.
- Every connection's source room and connected-room IDs resolved to rooms.

These checks do not yet establish that walls, doors, openings, coordinates, corridors, and Tiled layers are geometrically consistent or visually correct.

## 6. Source-preservation comparison

The v0.7 package contains **45 files**. Comparing each package file against a same-relative-path file on `main`:

- **33** package files have a same-path counterpart on `main`.
- **23** of those are byte-identical at the Git blob level.
- **10** have different blob contents.
- **12** have no same-path counterpart on `main`.

The 10 differing counterparts are:

- `COMPONENT_SYSTEM.md`
- `GENERATOR_SPEC.md`
- `PACKAGE_MANIFEST.json`
- `README.md`
- Six map/source-image `.import` metadata files

The 12 files without same-path counterparts are:

- `CHANGE_REPORT_v0_7.md`
- `DATA_SCHEMA_REFERENCE.md`
- `LICENSE.md`
- `OBJECT_GENERATION_SPEC.md`
- `VALIDATION_REPORT.md`
- `devlog_capture.gd`
- `devlog_editor_recorder.gd`
- `manifest.json`
- `object_generation_profiles.json`
- `ziva_agent.gdextension`
- `ziva_agent.gdextension.uid`
- `ziva_input_harness.gd`

This is a same-path comparison, not a complete proof that every v0.6 source file was copied or intentionally excluded. The six changed import metadata files need a targeted path/resource audit. The changed documentation and manifest files are expected to have v0.7 edits, but those edits still require content review.

## 7. Remaining checks — not performed in this pass

1. Full TMJ semantic validation: layer dimensions, tile-data lengths, unique layer/object IDs, tileset references, and external resource paths.
2. Full asset-path validation for every Godot import/resource reference.
3. Geometric bounds and wall/opening consistency checks, including coordinate-unit and floor-template alignment.
4. Complete source-file inventory and explicit disposition of every v0.6 file.
5. Hash manifest for every copied source file, not only same-path comparisons.
6. Automated Godot 4.8 headless import/load and project runtime tests.
7. Visual inspection of all three floor maps and their architectural previews.
8. Reconciliation of the 95 `source_room_type: "unclassified"` values.
9. Owner decisions for per-object room eligibility, spawn weights/quantities, placement zones/anchors/rotations/collision rules, condition distributions, and relocation behavior.

## 8. Acceptance statement

This pass is a **repository-data partial pass**. It is not a v0.7 acceptance decision and does not authorize merging into `main`.

No unresolved generation probabilities or other owner decisions were invented or filled in during this audit.
