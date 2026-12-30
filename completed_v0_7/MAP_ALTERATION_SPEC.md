# Authored Map Alteration Specification

## Core architecture

Zombie Hospital uses complete, fixed, authored maps. Every room, corridor, open-use area, and initial object inventory is designed before a randomized run. The system does not generate maps, rooms, room contents, or new object instances.

**Randomization is limited to changing and rearranging objects that already exist in the selected authored map.** The existing manifest is the complete source inventory for that run. A transformation may change an existing instance's position, orientation, condition, or physical pose, but may not create an additional instance or silently remove an instance from the map's inventory.

## Authoritative data

- `room_furnishing_manifest.json`: complete authored starting inventories and starting arrangements for all rooms and separately authored corridor/open-use-area fixtures.
- `objects.json`: object identity, descriptive data, component composition, provisional footprint, and original placement classification.
- The three `*_geometry.json` files: fixed authored map geometry and room/corridor relationships.
- `map_placement_policy.json`: owner-approved map-wide placement freedom.
- `EQUIPMENT_MODEL_REFERENCE.md` and `objects.json`: selected representative equipment models and published dimensions.
- `ROOM_LAYOUT_REUSE_INDEX.json`: exact repeated room designs that may be reused for rooms of the same intended type/function.

## Map-wide placement freedom

Every catalogue object can be placed on every square of every map. Room type, room identity, `home_room`, corridor/open-area identity, and room-local zones are never placement gates. The authored starting coordinate is not a reserved or permanent slot. Built-in, architectural, wall-mounted, ceiling-mounted, and variable-mounted catalogue classifications do not lock an object to its original position. Objects can be placed in detached floor state.

All four cardinal rotations are available. The only destination checks are map bounds, whether the object's footprint fits, and explicit overlap/stacking rules. Current geometry is uncalibrated `abstract_feet`, so the project must not claim exact square-by-square fit or physical collision certification yet.

## Randomized changes

The future alteration system operates on the instances already listed in the selected map:
- rearrange or relocate existing instances anywhere on the map;
- change orientation;
- change condition or pose;
- apply authored event-driven changes to existing objects.

It must preserve the source instance identity and object identity unless a separately authored transformation explicitly changes an instance's state. It must not roll for additional population, spawn new furnishings, choose room contents, or generate room geometry. No unapproved probabilities or weights are implied by this specification.

## Baseline guarantee

The baseline manifest remains the complete authored starting state and is reproduced exactly before alterations. Altered output must retain traceability to each original instance. The system must be able to report what changed without changing the source manifest.

## Out of scope

Procedural map generation, random room generation, room-local population, spawn weights, random object spawning, room-type destination weighting, and any generator that changes the authored map's object inventory are explicitly out of scope.
