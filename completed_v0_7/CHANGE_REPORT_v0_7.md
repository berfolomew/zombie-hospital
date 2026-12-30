# v0.7 Authored Map Change Report

## Governing design

The maps are fixed and fully authored. The system does not generate map geometry, rooms, room contents, or new object instances. Randomized runs may only change/rearrange instances already present in the selected map.

## Current package changes

- Preserved three fixed floor maps and their authored room geometry.
- Added 32 authored corridor/open-use-area fixture records with runtime rendering support.
- Reworked seven previously empty, identified room inventories.
- Added dedicated dental treatment, commercial laundry, and general radiography equipment to the catalogue.
- Authored room-specific inventories for Dental Clinic 201, Laundry 501, and X-Ray 601.
- Added map-wide placement policy: every catalogue object is eligible for every map square. Room identity, room type, home-room affinity, and room-local zones are not placement restrictions.
- Removed the old random placer configuration, object-generation profiles, and object-generation specification.
- Removed the seed/check-generation UI and changed prototype export to emit authored baselines only.

## Current totals

- 139 catalogue object types.
- 110 rooms.
- 832 room furnishing instances.
- 32 corridor/open-use-area fixture instances.
- Template room furnishing counts: 259, 274, and 299.

## Remaining furnishing work

- Redesign repetitive or placeholder-like room inventories across all three maps.
- Identify and assign the physical rehabilitation gym and central sterile processing department to the two intended large spaces only after matching those spaces to the source plan.
- Resolve the meaning of `EXPL. RM` and the intended capacity/function of Group Patient Room.
- Complete floor-level furnishing for corridors and open-use areas.
- Confirm provisional equipment footprints against selected models and calibrate the geometry before claiming square-level collision fit.

No map geometry was procedurally generated or altered by these furnishing changes.
