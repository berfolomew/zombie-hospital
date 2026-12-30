# Zombie Hospital — source-faithful connected-map prototype

## Active map design

The supplied floor plans are the spatial authority. Existing rooms retain their source-derived positions, proportions, groupings, and broad relationships. The map may add missing architectural structure—hallways, wall runs, doorways, and clearly necessary rooms—to make incomplete areas coherent and usable, but it must not rearrange the source rooms into a new generic layout.

The three source images are retained as visible-reference assets and can be toggled in the Godot viewer.

| Floor | Rooms | Baseline furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 39 | 221 |
| Outpatient clinic | 44 | 210 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **112** | **730** |

## Prototype features

- Three-floor selection and source-aligned room layout.
- Room selection and furnishing inventory inspector.
- Source-plan reference overlay.
- Corridor, wall, and door rendering from geometry data.
- Multiple door openings per wall are rendered as separate wall gaps.
- Baseline furnishing footprints and placement-class markers.
- Zoom, pan, fit-to-view, and tablet touch support.
- Seed entry with explicit blocked-generation reporting.
- Baseline-preserving JSON and machine-readable report export.

## Geometry completion status

The source-derived room coordinates have been restored after an earlier freeform pass moved rooms away from their reference relationships. Existing room positions and groupings remain the foundation for all three floors.

Each floor now has explicit source-map bounds (96 × 79 or 96 × 63 map units). The viewer renders the full enclosed map area as continuous default floor and draws a perimeter wall around it. Authored room walls define enclosed rooms; their door openings are left clear. Corridor rectangles are optional visual annotations, not the only walkable space. Larger open areas can remain open public/staff floor space.

Every room now has at least one door record, and each door record is checked against a matching opening in its `room_a` wall. The static validator also checks that room bounds fit inside the declared map bounds. This closes the missing-door and truncated-map-boundary issues found in the completion audit.

The geometry is still not a calibrated navigation mesh. Automated data checks and the Godot smoke test do not certify physical accessibility, collision-safe movement, or every possible path through the rendered floor. Geometry values use uncalibrated `abstract_feet`; they are not construction dimensions.
## Generation status

**Procedural furnishing remains intentionally blocked.** Canonical per-object profiles still contain owner-decision-required nulls for eligibility, population weights, placement zones, condition distributions, and relocation. The seed path is a repeatable blocked-generation path, not meaningful procedural variety.

Preserve the authored furnishing baseline exactly. Do not invent additions, silently move authored items, or infer room eligibility from catalogue `home_room` affinity.

## Validation

Run the static validator:

```bash
python completed_v0_7/validate_prototype_data.py
```

Run the Godot 4.8 smoke test after editor import:

```bash
godot --headless --path . --script res://completed_v0_7/prototype_smoke_test.gd
```

Automated consistency checks do not replace visual review against the source plans or prove collision-safe navigation.

## Owner-approved generation work still required

Before procedural population can be enabled, approve per-object rules for:
1. Eligible room types and relative population weights.
2. Valid placement zones and positions.
3. Condition-state distributions, with room/event modifiers where applicable.
4. Relocation behavior.
