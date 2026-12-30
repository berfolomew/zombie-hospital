# Zombie Hospital — Authored Map Foundation

This package contains fixed, complete authored hospital maps and their initial object inventories. It is not a map generator. See `MAP_ALTERATION_SPEC.md` for the governing design: randomization may only change or rearrange objects already present in the selected map. No rooms, map geometry, or object instances are randomly generated.

All catalogue objects may be placed on every map square. Room identity, room type, home-room affinity, corridor identity, and room-local zones are not placement restrictions. Footprint fit and explicit overlap rules are separate checks. The current map geometry remains uncalibrated `abstract_feet`; exact tactical-square fit is not certified.

The fixed authored baseline remains 110 rooms and 827 room furnishing instances, plus 32 corridor/open-use-area fixtures. Room geometry is unchanged by object alterations.
