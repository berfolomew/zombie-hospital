# Validation Report — Authored Map Package

## Current design validation

The package now treats the three hospital maps as fixed authored environments. Random map generation, random room generation, random room population, random object spawning, spawn weights, and room-type destination weighting are out of scope and their former configuration/profile files have been removed.

The authored baseline is the source set for randomized runs. Each run may change or rearrange existing object instances only. No new instance may be spawned by randomization.

## Data totals

- 139 catalogue objects.
- 40 component definitions.
- 110 rooms.
- 916 room furnishing instances.
- 45 corridor/open-use-area fixtures (32 wall-adjacent and 13 floor-level open-area furnishings).
- Room furnishing counts: clinical/diagnostic 259; outpatient 274; inpatient rehabilitation 383.

The seven Four-Patient Rooms now share one exact 30-object four-station layout, and the three Single Patient Rooms share one exact eight-object single-station layout. This redesign increases the authored room baseline to 916 instances. The validator and smoke-test expected counts have been updated accordingly.

## Placement policy

All catalogue objects are eligible for every square of every map. Home-room affinity, room type, room identity, corridor/open-area identity, and room-local zones are not placement gates. Authored starting positions are not reserved. Cardinal rotations and detached placement states are allowed. Footprint fit and explicit overlap rules remain separate checks.

## Verification status

The Python validator and Godot smoke-test source were updated to the new counts and architecture. The updated tests have not yet been executed in this work session. Do not treat this report as a new passing runtime test.

Geometry remains uncalibrated `abstract_feet`. These data checks cannot certify physical collision safety, real-world dimensions, or exact square-level placement.
