# Zombie Hospital Data Foundation — Specification v0.7

> **IMPLEMENTATION HOLD.** Owner review and approval of this data/specification package is required before any generator implementation. This is not a game-building assignment.

## Scope

The v0.7 deliverable is a coherent data and specification foundation, not an application. No gameplay, generator UI, player, zombie, combat, movement, pathfinding, or world map is in scope.

## Authority

| Concern | Authoritative source | Notes |
|---|---|---|
| Catalogue identity/descriptions/footprints/mounting/components | `objects.json` | All existing IDs and authored descriptions preserved; current physical estimates provisional. |
| Generalized component names and definitions | `component_library.json` | Must not erase catalogue `component_parts`. |
| Exact authored baseline, room assignments, positions, rotations | `room_furnishing_manifest.json` | Preserve 95 rooms and all 757 instances. |
| Current room geometry and links | Three `*_geometry.json` files | Abstract units only; calibration unresolved. |
| Object population/placement/condition design | `OBJECT_GENERATION_SPEC.md` | No unapproved probability defaults. |
| Cross-check/reference | `baseline_furnishing.json`, `floor_templates.json`, `template_index.json`, TMJ, images, previews | Never silently override authorities. |
| Historical v0.6 behavior | `random_placer_config.json` | Retained as provenance; inherited probabilities are not approved. |

## Immutable conventions and preservation

Keep catalogue 130 objects, authored baseline 757 instances/95 rooms, template counts 30/36/29, room identities and relationships, object IDs, component mappings/descriptions, source descriptions, source images, and baseline positions/rotations. Do not recreate or infer the original ZIP; no ZIP is present in this project inventory. Root source files remain unchanged; this package is separate.

Tactical occupancy uses a 2x2-foot square, one standing unit 1x1, standard bed 2x4, and physical dimensions round up per axis. Existing dimensions are provisional estimates, not confirmed measurements. Mounted items have zero floor occupancy until detached; relocated mounted items detach, occupy their footprint, and cannot remount. Architectural objects never relocate.

## Geometry limits

Geometry JSON specifies `abstract_feet`; it is not calibrated real-world scale. Do not divide by two or assert tactical-grid room containment. TMJ layers include approximate annotations and are not collision authority. Position validity, room-scale collision, and precise wall/door placement are unverified pending calibration and tracing.

## Future generator contract

Implement the exact authored baseline first. Then run distinct, reproducibly seeded population, placement, condition, pose, and relocation stages as described in `OBJECT_GENERATION_SPEC.md`. Profiles are per-object, with no generic probability fallback. Unknown or unapproved numeric parameters remain null and block execution; do not inherit v0.6 mobility probabilities. Report blocked actions; never silently move authored items. Validate all references and report geometry limitations.

## Acceptance gate

Owner must approve unresolved items listed in `VALIDATION_REPORT.md` and `CHANGE_REPORT_v0_7.md`; then a separate implementation milestone can define exact runtime deliverables and tests. No claim of application-level acceptance is made here.