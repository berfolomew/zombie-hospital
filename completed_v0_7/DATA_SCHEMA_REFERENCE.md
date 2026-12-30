# Data schema reference — authored maps and object alterations

## Core relationships

- room_furnishing_manifest.json references objects.json by object ID.
- Manifest template and room IDs correspond to the three fixed geometry files.
- Object component IDs resolve to component_library.json.
- Template index and floor-template records cross-reference TMJ/source assets.
- map_placement_policy.json is authoritative for unrestricted placement across all map squares.
- MAP_ALTERATION_SPEC.md is authoritative for the randomized alteration boundary.

## Key fields

- Object: stable ID, name/category/home-room description, component_parts, component_ids, provisional grid_width/grid_depth, footprint_status, placement_type, and floor_occupancy.
- Baseline room record: unique instance ID, catalogue ID, initial normalized room-local position, rotation, and display placement class.
- Corridor/open-use-area baseline record: unique instance ID, catalogue ID, corridor/open-area geometry ID, and absolute world_position.
- Geometry: fixed template ID, abstract_feet units, authored rooms, corridors, and architectural relationships.

## Authority and restrictions

The maps and their initial object inventories are fully authored. Randomization may only change/rearrange instances already present in the selected map. It must not generate maps, rooms, room contents, or additional object instances.

Every catalogue object is eligible for every square on every map. Home-room affinity, room type, room identity, corridor/open-area identity, and room-local zones are not placement restrictions. Footprint fit and explicit overlap/stacking rules are separate checks.

Current geometry is not calibrated. Provisional footprints must not be presented as measured physical dimensions or collision-certified tactical placement.
