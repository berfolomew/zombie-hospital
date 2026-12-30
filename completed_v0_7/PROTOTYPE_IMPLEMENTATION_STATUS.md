# Prototype implementation status — fixed authored maps

## Current implementation

- Three fixed authored floor maps are preserved; room geometry is not procedurally generated.
- The baseline contains 110 rooms and 922 room furnishing instances, plus 45 separately authored corridor/open-use-area fixture instances: 967 records combined. Per floor, room-only/corridor/combined counts are 259/29/288, 274/8/282, and 389/8/397.
- The catalogue contains 139 object types and 40 component definitions.
- The map viewer displays the three floors, source-plan reference images, room labels, doors, corridors, and furnishing footprints.
- The prototype inspects room inventories and exports the authored baseline.
- The former seed/check-generation controls have been removed.
- The old random placer configuration, object-generation profiles, and object-generation specifications have been removed.
- Nine dedicated dental/laundry/radiography catalogue objects now have selected representative models and manufacturer dimension references. The FWFC tube-stand floor footprint remains provisional.
- Eighteen exact repeated-room layout groups are indexed in `ROOM_LAYOUT_REUSE_INDEX.json`.

## Governing design boundary

Randomization may only change or rearrange object instances already present in the selected authored map. It cannot generate map geometry, rooms, room contents, or additional object instances. The authored manifest is the complete source inventory for each run.

Every catalogue object may be placed on every square of every map. Room type, room identity, home-room affinity, corridor/open-area identity, and within-room zones never restrict placement. Starting coordinates are not reserved. Footprint fit and explicit overlap/stacking rules remain separate. See `MAP_ALTERATION_SPEC.md` and `map_placement_policy.json`.

## Milestone 1 acceptance status

**OWNER APPROVED — MILESTONE 1 ACCEPTED.**

- Python data validation passed on source/data commit `4526ec0f79378c75c8256e541e07163c2aa4e59b` (the current branch head `7de68c83e09ebcc4ae6ea2d3681e847fbb22041a` adds documentation only): all three maps checked; 110 rooms; 922 room objects; 45 separate corridor/open-area fixtures; 139 catalogue objects; 40 components; no geometry warnings.
- Godot 4.8 smoke test passed on parent commit `92fbcf4f690b75f4b54f6bb887db2c3c3a90eea1`. It exercised all three map templates, expected counts, source textures, room selection/inspection, zoom/fit, manifest snapshot preservation, and one authored-baseline export. The only later commit before the current head changed the data-validation workflow trigger, not prototype/test source.
- The smoke test does not compare repeated exports; repeat-export equivalence remains untested.
- Owner visual review is complete: the owner said “Maps look great” and then explicitly stated “Then I officially approve.” This is recorded as approval of all three populated authored base maps.
- The local worktree state cannot be established from GitHub alone.

See `BASE_MAP_ACCEPTANCE_REVIEW.md` for run links, exact scope, and remaining acceptance gate.

## Complete room inventory audit

`ROOM_INVENTORY_AUDIT.md` records the review of all 110 rooms: 110 furnished, 922 room objects, 18 exact repeated-layout groups covering 78 rooms, and 32 furnished singleton layouts. `EXPL. RM` now has a distinct `equipment_storage` profile with six catalogue-backed furnishings; the source abbreviation remains unresolved. The Group Patient Room and counseling/office distinctions are deliberately not collapsed into assumed equivalents.

## Room design reuse

Where multiple rooms have the same intended type/function, one authored baseline design may be copied exactly to the other rooms of that same type. The current exact-match groups (covering 78 rooms) are documented in `ROOM_LAYOUT_REUSE_INDEX.json`. Each copy keeps its own instance IDs. This is manual authored-data reuse, not procedural room population.

## Patient-room baseline redesign

The seven Four-Patient Rooms now share one exact four-station, 30-object layout. The three Single Patient Rooms now share one exact single-station, eight-object layout. Group Patient Room remains unchanged pending clarification of its intended function/capacity.

## Current room-specific furnishing work

Dedicated equipment and layouts are present for Dental Clinic 201, Laundry 501, and X-Ray 601. Seven earlier identified empty rooms also have authored layouts. Model measurements are stored in `objects.json` and detailed in `EQUIPMENT_MODEL_REFERENCE.md`. The selected model dimensions do not calibrate the current map geometry or prove room fit.

## Owner acceptance

**Milestone 1 — all three populated authored base maps: ACCEPTED.** The owner has explicitly approved the maps after visual review and confirmation that their object populations match the agreed baseline. This is an owner signoff, distinct from the automated validation evidence above. Acceptance does not claim that every possible UI behavior or untested property is verified, and does not authorize procedural generation or random spawning.

## Verification limits

Automated validation and the current smoke-test scope are recorded in `BASE_MAP_ACCEPTANCE_REVIEW.md`. Geometry remains uncalibrated `abstract_feet`. No physical collision safety, exact square-level fit, or real-world room-dimension certification is claimed. Owner visual review and approval of the three base maps are complete. Device-specific review beyond the owner’s stated visual approval is not separately documented. The interactive unrestricted build-mode editor has not yet been implemented.

No procedural map generation, room generation, furnishing population, or random object spawning is implemented or authorized.
