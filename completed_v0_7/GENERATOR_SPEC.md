# Zombie Hospital Data Foundation — Specification v0.7

# Authored-map furnishing milestone

> The floor geometry remains authored and fixed. This milestone adds deterministic furnishings to existing rooms, corridors, and open-use areas. It does not generate or alter room geometry, and it does not implement random chaos transforms.

## Scope

The package contains a Godot map-and-furnishing inspection prototype and an authored baseline. The current furnishing work preserves the three supplied floor plans and adds corridor/open-use-area fixture records. It is not a procedural map generator and does not implement gameplay, players, zombies, combat, movement, or pathfinding.

## Authority

| Concern | Authoritative source | Notes |
|---|---|---|
| Catalogue identity/descriptions/footprints/mounting/components | `objects.json` | All existing IDs and authored descriptions preserved; current physical estimates provisional. |
| Generalized component names and definitions | `component_library.json` | Must not erase catalogue `component_parts`. |
| Exact authored room baseline, room assignments, positions, rotations | `room_furnishing_manifest.json` | 110 rooms and 787 room furnishing instances. |
| Current room geometry and links | Three `*_geometry.json` files | Abstract units only; calibration unresolved. |
| Object population/placement/condition design | `OBJECT_GENERATION_SPEC.md` | No unapproved probability defaults. |
| Cross-check/reference | `baseline_furnishing.json`, `floor_templates.json`, `template_index.json`, TMJ, images, previews | Never silently override authorities. |
| Historical v0.6 behavior | `random_placer_config.json` | Retained as provenance; inherited probabilities are not approved. |

## Immutable conventions and preservation

Keep catalogue 130 objects, authored room baseline 787 instances/110 rooms, template counts 37/44/29, room identities and relationships, object IDs, component mappings/descriptions, source descriptions, source images, and existing room positions/rotations. Corridor/open-use-area furnishings are additional authored records and do not replace room furnishings. Do not recreate or infer the original ZIP; no ZIP is present in this project inventory. Root source files remain unchanged; this package is separate.

Tactical occupancy uses a 2x2-foot square, one standing unit 1x1, standard bed 2x4, and physical dimensions round up per axis. Existing dimensions are provisional estimates, not confirmed measurements. Mounted items have zero floor occupancy until detached; relocated mounted items detach, occupy their footprint, and cannot remount. Architectural objects never relocate.

## Geometry limits

Geometry JSON specifies `abstract_feet`; it is not calibrated real-world scale. Do not divide by two or assert tactical-grid room containment. TMJ layers include approximate annotations and are not collision authority. Position validity, room-scale collision, and precise wall/door placement are unverified pending calibration and tracing.

## Future generator contract

The exact authored baseline is displayed first. Corridor/open-use-area fixture records use `corridor_id` plus absolute `world_position` within the matching geometry record; the runtime renders these without pretending they are room-local coordinates. Future random population, placement, condition, pose, and relocation stages remain separate and must follow `OBJECT_GENERATION_SPEC.md`. Profiles are per-object, with no generic probability fallback. Unknown or unapproved numeric parameters remain null and block execution; do not inherit v0.6 mobility probabilities. Report blocked actions; never silently move authored items. Validate all references and report geometry limitations.

## Acceptance gate

The corridor/open-use-area fixture data is statically checked for valid catalogue references, known geometry IDs, in-bounds anchors, and supported mounted placement classes. This does not certify physical collision safety, calibrated scale, or visual alignment. Room-by-room furnishing redesign and the two proposed large-space conversions remain separate authoring work; ambiguous room identities are not silently inferred.