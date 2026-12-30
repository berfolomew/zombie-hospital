# Hospital Floor Generator — Implementation Specification v0.6

> **HOLD: do not implement the generator yet.** Parts of the randomization specification are still inherited from earlier versions and not finalized (section 7).

This document replaces all earlier versions. Where anything conflicts with it, this document governs.

## 1. Deliverable and scope
A standalone, runnable generator prototype that loads one of three supplied Tiled floorplan templates, instantiates the authored baseline furnishing, applies seeded random changes, validates the result, and displays the floor and its contents.

IN: template loading; room parsing; baseline instantiation; seeded random placer (after section 7 is corrected); condition changes; room/object inspection UI; seed input; batch statistics; validation; automated tests.

OUT: survivors, zombies, player characters, movement, combat, tactical turns, events and event protocols, strategic command, crafting, resource simulation, pathfinding, campaign saves, high-end graphics. Placeholder visuals are expected.

## 2. Data authority
| Data | Authority |
|---|---|
| Rooms, walls, doors, corridors, connections | `floorplan_templates/*_geometry.json` |
| Per-room baseline inventory, positions, rotations | `room_furnishing_manifest.json` (95 rooms; count in `PACKAGE_MANIFEST.json` and section 8) |
| Object catalogue, tactical footprints, placement type | `objects.json` (130 objects) |
| Component classes | `component_library.json`, with `component_parts` / `component_ids` in `objects.json` |
| Cross-check only | `baseline_furnishing.json`, `floor_templates.json` |
| Visual reference | `.tmj` files, source images, SVG previews |

The `.tmj` room rectangles are approximate first-pass annotations over an empty tile grid and are superseded by the geometry files. The geometry is a game-ready creative interpretation, not a construction blueprint.

## 3. Tactical grid and footprints
- One tactical grid square is **2 ft x 2 ft**. A standing character/unit is **1 x 1**.
- A standard hospital bed is **2 x 4**, provisional. Birthing bed, operating table and stretcher are also 2 x 4.
- Footprints are the same in every room. Rotating 90 or 270 degrees swaps width and depth.
- Convert physical dimensions by rounding **up** on each axis. 
- Specialized variants may differ only when their physical dimensions justify it.

### Fields on every catalogue object
| Field | Values |
|---|---|
| `grid_width`, `grid_depth` | positive integer, or `null` |
| `footprint_status` | `confirmed`, `provisional`, `unknown` |
| `placement_type` | `freestanding`, `built_in`, `wall_mounted`, `ceiling_mounted`, `variable_mounted` (wall or ceiling), `architectural`, `variable` (not established) |
| `floor_occupancy` | `occupies`, `none`, `undetermined`: the **original** state |
| `footprint_basis` | plain-text assumption or reason |

`grid_width` and `grid_depth` are integers exactly when the status is `provisional` or `confirmed`. No object is `confirmed` yet.

### Mounted objects
Wall-, ceiling- and variable-mounted objects have dimensions but take **no floor squares while mounted**. If one is relocated, it is detached: it lies on the floor, occupies its footprint, takes part in collision checks and is not remounted. This applies even if the destination is the same room. A damaged or destroyed object that did not relocate is still mounted.

### Architectural objects
`architectural` objects (door, window, carpet tile, acoustic panel) have dimensions, are represented by the architecture rather than occupying floor squares, and never relocate.

### Unresolved objects
The catalogue currently has none. If an object with `unknown` dimensions is added later, do not substitute 1 x 1; report a warning.

Tabletop and undefined-size objects are not part of the catalogue (`retired_object_ids` in `objects.json`). Do not reintroduce them.

## 4. Placement data versus physical size
`position`, `rotation_deg`, `footprint_normalized` and `placement_class` in the manifest are room-relative layout anchors. They are not physical or tactical dimensions, and `placement_class` is not the mounting authority (use `placement_type`). Do not rearrange, add or remove baseline records.

## 5. Room geometry calibration (unresolved)
Geometry files declare `"units": "abstract_feet"`. Do not assume these are real feet, divide by two to get squares, invent measurements or resize rooms. Grid-based containment and collision results cannot be treated as final until rooms are calibrated.

## 6. Baseline pipeline, validation and display
1. Choose a template and seed.
2. Load rooms from the geometry file.
3. Instantiate the manifest records exactly. Each instance keeps: instance ID, object ID, home room type, baseline room ID, current room ID, baseline position, current position, mobility class, physical condition, and pose/orientation state.
4. Apply random changes (**held, section 7**).
5. Validate. Report baseline collisions or containment failures as data issues; do not silently move authored records.
6. Display: whole floor with room identities and objects; room inspection (instances, condition, original and current room, position); baseline/generated toggle; seed entry and regeneration; counts, condition breakdown and validation errors; batch summary for at least 100 seeds.

Physical condition is separate from relocation. A displaced pose (knocked over or reoriented) is not a change of room.

## 7. Randomization — partly decided, NOT finalized
Decided:
- Mounted objects can relocate, at a lower rate than floor-standing movable objects, and detach to the floor when they do.
- Architectural objects never relocate.
- Floor-standing fixed fixtures and building systems never relocate.

`random_placer_config.json` implements this with `relocation_class`, which overrides the mobility-class relocation probability. The mounted rate of **0.05** is a placeholder below the lowest floor-standing movable rate (0.12).

Still inherited and **not** the user's finalized random-placement model: the other mobility-class relocation probabilities, the independent per-object condition distributions, condition/relocation independence, destination room-type weights and per-object relocation flags for floor-standing objects. These need a separate correction before Ziva implements the generator. Do not tune or test against them as requirements.

## 8. Tests and acceptance
- All three templates load with 30, 36 and 29 rooms.
- All object IDs resolve to the catalogue; instance IDs are unique.
- Baseline instantiation reproduces every manifest record (757).
- Footprint fields satisfy section 3; the standard bed is 2 x 4.
- Unrelocated mounted objects take no floor squares; relocated ones do.
- Architectural objects never relocate.
- Same template and seed give identical logical output.
- UI shows seed, room count, object count and validation errors.
- Automated tests, run commands, README and a Git commit are included.

Probability acceptance criteria will be written with the remaining randomizer correction.

## 9. Future extension (not in scope)
State-dependent footprints (folded, opened, deployed, dismantled). Use one footprint per object for now.
