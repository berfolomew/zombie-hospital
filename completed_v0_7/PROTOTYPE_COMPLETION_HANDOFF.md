# Prototype Handoff — Fixed Authored Hospital Maps

**Target branch:** repair-v0-7-foundation  
**Scope:** Godot 4.8 map and furnishing inspection/export prototype.  
**Main branch:** untouched; do not merge or rebase without explicit owner approval.

## Current baseline

| Floor | Rooms | Room furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 37 | 259 |
| Outpatient clinic | 44 | 274 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **110** | **832** |

There are also 45 separately authored corridor/open-use-area fixture instances: 32 wall-adjacent fixtures and 13 floor-level furnishings in waiting/play areas. The catalogue contains 139 object types.

## Governing architecture

The maps are fixed and fully authored. No map generation, room generation, random room population, or random object spawning is allowed. A randomized run may only change/rearrange instances already present in the selected map. The initial manifest is the complete inventory for that run.

Every catalogue object may be placed on every square of every map. Room identity, room type, home-room affinity, corridor/open-area identity, and within-room zones are not placement restrictions. Starting positions are not reserved. Footprint fit and explicit overlap/stacking rules are separate checks.

## Recent furnishing work

- Added authored corridor/open-use-area fixtures with absolute geometry anchors.
- Added room-specific inventories for Administration Office 101, Ultrasound 603, Exam 304, Exam 302, Nurse Station 316, Male Changing 303, and Female Changing 301.
- Added dedicated dental, commercial laundry, and radiography equipment to the catalogue.
- Authored Dental Clinic 201, Laundry 501, and X-Ray 601 layouts.

## Remaining work

- Redesign repetitive/placeholder room inventories across all three maps.
- Match the two intended large-space concepts—physical rehabilitation gym and central sterile processing department—to their exact source-plan spaces before assigning them.
- Resolve the meaning of EXPL. RM and Group Patient Room's intended function/capacity.
- Finish corridor/open-area floor furnishing.
- Confirm provisional object footprints against selected equipment models and calibrate geometry before claiming exact tactical-square placement.

## Verification

Static consistency was inspected after the latest catalogue/manifest changes. The updated Python validator and Godot smoke test have not yet been executed in this work session. Geometry remains uncalibrated abstract_feet; physical collision safety and real-world dimensions are not certified.
