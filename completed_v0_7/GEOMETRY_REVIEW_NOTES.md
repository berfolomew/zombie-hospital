# Geometry Review Notes — Source-Faithful Restoration

## Current direction

The source floor plans remain the authority for existing room locations, proportions, groupings, and broad spatial relationships. The prior freeform connected-layout pass was incorrect because it moved rooms away from those relationships.

The source-derived room coordinates, source-era corridor annotations, wall records, doorway records, and room connection records have been restored as the basis for the next completion pass.

## Current room totals

- Clinical and diagnostic: 39 rooms.
- Outpatient clinic: 44 rooms.
- Inpatient rehabilitation: 29 rooms.
- Total: 112 rooms and 730 authored baseline furnishing instances.

## Known remaining issue

The restored source-based connection records are not fully connected. Current connected components show that some room groups still lack a corridor or doorway path to the rest of their floor. This is the intended area for fabrication: add missing hallways, wall sections, doors, and genuinely missing spaces in the open areas between source rooms.

Do not move or rearrange the source rooms to make a generic corridor pattern. Any added corridor must be placed in a plausible blank/open area and physically meet the relevant door openings.

## Rendering

The Godot viewer renders corridors, room walls, and door markers from the geometry files. Wall rendering supports multiple openings per wall. The source-plan overlay remains available for direct comparison.

## Limits

The geometry uses uncalibrated `abstract_feet`. Connectivity and visual alignment do not certify physical scale, collision safety, or tactical pathfinding. Procedural furnishing remains blocked until owner-approved per-object rules are supplied.
