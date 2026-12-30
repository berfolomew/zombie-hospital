# Zombie Hospital

Zombie Hospital is built from fixed, fully authored hospital maps. Rooms, corridors, open areas, and their initial object inventories are designed in advance.

Randomization does not generate maps, rooms, or furnishings. It only changes and rearranges objects already present in the selected authored map. The full baseline inventory is retained and serves as the source set for every randomized run.

Every catalogue object may be placed on every square of every map. Room identity, room type, home-room affinity, and within-room zones do not restrict placement. Footprint fit and explicit overlap rules remain separate considerations.

The active implementation package is in `completed_v0_7/`. See its `README_PROTOTYPE.md` and `MAP_ALTERATION_SPEC.md` for the current map and object-alteration design.
