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

**NOT ACCEPTED — UNVERIFIED checks remain.** The user-designated accounting is documented as 922 room objects and 45 separate corridor/open-area fixtures (967 combined), but the actual Python validator, automated smoke test/export comparison, Git branch/commit state, Actions result, and visual inspection of all three floors have not all passed in this environment. A Godot scene launch showed the clinical floor and runtime internal validation PASS; this alone does not satisfy acceptance. See `BASE_MAP_ACCEPTANCE_REVIEW.md` for detailed evidence and limitations.

## Complete room inventory audit

`ROOM_INVENTORY_AUDIT.md` records the review of all 110 rooms: 110 furnished, 922 room objects, 18 exact repeated-layout groups covering 78 rooms, and 32 furnished singleton layouts. `EXPL. RM` now has a distinct `equipment_storage` profile with six catalogue-backed furnishings; the source abbreviation remains unresolved. The Group Patient Room and counseling/office distinctions are deliberately not collapsed into assumed equivalents.

## Room design reuse

Where multiple rooms have the same intended type/function, one authored baseline design may be copied exactly to the other rooms of that same type. The current exact-match groups (covering 78 rooms) are documented in `ROOM_LAYOUT_REUSE_INDEX.json`. Each copy keeps its own instance IDs. This is manual authored-data reuse, not procedural room population.

## Patient-room baseline redesign

The seven Four-Patient Rooms now share one exact four-station, 30-object layout. The three Single Patient Rooms now share one exact single-station, eight-object layout. Group Patient Room remains unchanged pending clarification of its intended function/capacity.

## Current room-specific furnishing work

Dedicated equipment and layouts are present for Dental Clinic 201, Laundry 501, and X-Ray 601. Seven earlier identified empty rooms also have authored layouts. Model measurements are stored in `objects.json` and detailed in `EQUIPMENT_MODEL_REFERENCE.md`. The selected model dimensions do not calibrate the current map geometry or prove room fit.

## Verification limits

Static source-side consistency checks were performed after the catalogue and manifest updates: 139 catalogue objects, 110 rooms, 922 room furnishings, 45 corridor fixtures, unique instance IDs, and valid catalogue/component references. This was a model-side static inspection, not an executed Python validator or Godot runtime test in this work session.

Geometry remains uncalibrated `abstract_feet`. No physical collision safety, exact square-level fit, or real-world room-dimension certification is claimed. Human visual/device review remains outstanding. The interactive unrestricted build-mode editor has not yet been implemented.
