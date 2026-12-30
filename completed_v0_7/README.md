# Zombie Hospital — v0.7 Authored Map Package

This folder contains fixed, complete authored maps and their initial object inventories. It is not a procedural map generator. No map geometry, rooms, room contents, or new object instances are generated at runtime.

Randomized runs may only change or rearrange existing object instances. Every catalogue object is eligible for every square on every map, with no room-type, room-identity, corridor, or room-zone restrictions. See `MAP_ALTERATION_SPEC.md` and `map_placement_policy.json`.

## Current authored baseline

- 110 rooms across three fixed floor maps.
- 922 room furnishing instances.
- 45 separately authored corridor/open-use-area fixtures (32 wall-adjacent and 13 floor-level).
- 139 catalogue object types and 40 component definitions.
- Dedicated layouts for Dental Clinic 201, Laundry 501, and X-Ray 601.
- Nine selected representative equipment models with dimensions recorded in `EQUIPMENT_MODEL_REFERENCE.md`.
- Eighteen exact repeated-layout groups covering 78 rooms, documented in `ROOM_LAYOUT_REUSE_INDEX.json`.
- Complete 110-room inventory review in `ROOM_INVENTORY_AUDIT.md`; the formerly abbreviated `EXPL. RM` is furnished as a distinct equipment-storage room; its source abbreviation remains unresolved.

## Prototype

The Godot prototype inspects the authored maps, shows room inventories and furnishings, and exports the baseline. It has no seed-based generation or random spawning controls. Geometry remains uncalibrated `abstract_feet`; exact physical collision fit is not certified. The interactive unrestricted build-mode editor remains future work.

The source-plan images are retained as references/provenance. The active maps are deliberately authored gameplay layouts, not exact architectural reconstructions of the source plans.
