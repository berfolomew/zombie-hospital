# Zombie Hospital — v0.7 Authored Map Package

This folder contains fixed, complete authored maps and their initial object inventories. It is not a procedural map generator. No map geometry, rooms, room contents, or new object instances are generated at runtime.

Randomized runs may only change or rearrange existing object instances. Every catalogue object is eligible for every square on every map, with no room-type, room-identity, corridor, or room-zone restrictions. See `MAP_ALTERATION_SPEC.md` and `map_placement_policy.json`.

## Current authored baseline

- 110 rooms across three fixed floor maps.
- 832 room furnishing instances.
- 32 separately authored corridor/open-use-area fixtures.
- 139 catalogue object types.
- New dedicated layouts for Dental Clinic 201, Laundry 501, and X-Ray 601.

## Prototype

The Godot prototype inspects the authored maps, shows room inventories and furnishings, and exports the baseline. It has no seed-based generation or random spawning controls. Geometry remains uncalibrated `abstract_feet`; exact physical collision fit is not certified.
