# Prototype implementation status — fixed authored maps

## Current implementation

- Three fixed authored floor maps are preserved; room geometry is not procedurally generated.
- The baseline contains 110 rooms and 832 room furnishing instances, plus 32 corridor/open-use-area fixture instances.
- The catalogue contains 139 object types and 40 component definitions.
- The map viewer displays the three floors, source-plan references, room labels, doors, corridors, and furnishing footprints.
- The prototype inspects room inventories and exports the authored baseline.
- The former seed/check-generation controls have been removed.
- The old random placer configuration, object-generation profiles, and object-generation specification have been removed.

## Governing design boundary

Randomization may only change or rearrange object instances already present in the selected authored map. It cannot generate map geometry, rooms, room contents, or additional object instances. The authored manifest is the complete source inventory for each run.

Every catalogue object may be placed on every square of every map. Room type, room identity, home-room affinity, corridor/open-area identity, and within-room zones never restrict placement. Starting coordinates are not reserved. Footprint fit and explicit overlap/stacking rules remain separate. See MAP_ALTERATION_SPEC.md and map_placement_policy.json.

## Current room-specific furnishing work

Dedicated equipment and layouts are now present for Dental Clinic 201, Laundry 501, and X-Ray 601. Seven earlier identified empty rooms also have authored layouts. New equipment footprints remain provisional pending model selection.

## Verification limits

Static source-side consistency checks were performed after the catalogue and manifest updates: 139 catalogue objects, 110 rooms, 832 room furnishings, 32 corridor fixtures, unique instance IDs, and valid catalogue/component references. This was a model-side static inspection, not an executed Python validator or Godot runtime test.

Geometry remains uncalibrated abstract_feet. No physical collision safety, exact square-level fit, or real-world dimension certification is claimed. Human visual/device review remains outstanding.
