# Prototype Handoff — Fixed Authored Hospital Maps

**Target branch:** repair-v0-7-foundation  
**Scope:** Godot 4.8 map and furnishing inspection/export prototype.  
**Main branch:** untouched; do not merge or rebase without explicit owner approval.

## Current baseline

| Floor | Rooms | Room furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 37 | 259 |
| Outpatient clinic | 44 | 274 |
| Inpatient rehabilitation | 29 | 389 |
| **Total** | **110** | **922** |

There are also 45 separately authored corridor/open-use-area fixture instances: 32 wall-adjacent fixtures and 13 floor-level furnishings in clinical-floor waiting/play areas. The catalogue contains 139 object types and 40 component definitions.

## Governing architecture

The maps are fixed and fully authored. No map generation, room generation, random room population, or random object spawning is allowed. A randomized run may only change/rearrange instances already present in the selected map. The initial manifest is the complete inventory for that run.

Every catalogue object may be placed on every square of every map. Room identity, room type, home-room affinity, corridor/open-area identity, and within-room zones are not placement restrictions. Starting positions are not reserved. Footprint fit and explicit overlap/stacking rules are separate checks.

## Recent furnishing and equipment work

- Added authored corridor/open-use-area fixtures with absolute geometry anchors.
- Added room-specific inventories for Administration Office 101, Ultrasound 603, Exam 304, Exam 302, Nurse Station 316, Male Changing 303, and Female Changing 301.
- Added dedicated dental, commercial laundry, and radiography equipment to the catalogue.
- Authored Dental Clinic 201, Laundry 501, and X-Ray 601 layouts.
- Redesigned all seven four-patient rooms to share one four-station layout and all three single-patient rooms to share one single-station layout.
- Selected representative models and recorded manufacturer dimensions for the nine dedicated equipment catalogue objects. See `EQUIPMENT_MODEL_REFERENCE.md`.
- Added `ROOM_LAYOUT_REUSE_INDEX.json` for 18 exact repeated-room layout groups covering 78 rooms. The rooms share object types and normalized placements but retain unique instance IDs.

## Remaining work

- Continue room-by-room redesign; use exact copied layouts for rooms of the same intended type/function rather than inventing unnecessary differences.
- Match the two intended large-space concepts—physical rehabilitation gym and central sterile processing department—to their exact intended spaces before assigning them.
- The source meaning of EXPL. RM remains unknown; it has been assigned a distinct equipment-storage function with six catalogue-backed furnishings. Group Patient Room's intended function/capacity remains unresolved.
- Continue floor-level corridor/open-area furnishing across outpatient and inpatient maps.
- Obtain the dimensioned DEL MEDICAL FWFC rail/base drawing; its tactical footprint remains provisional.
- Calibrate geometry before claiming exact tactical-square placement or real-world room fit.
- Implement the interactive unrestricted build-mode editor.

## Verification

Static consistency was inspected after the latest catalogue/manifest changes. The updated Python validator and Godot smoke test have not yet been executed in this work session. Geometry remains uncalibrated `abstract_feet`; physical collision safety and real-world room dimensions are not certified.
