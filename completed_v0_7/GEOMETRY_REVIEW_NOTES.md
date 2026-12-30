# Historical geometry review notes

**Status: superseded by the freeform connected layout.**

The findings in this document describe anomalies in the earlier source-plan-derived wall and doorway geometry. Those source-plan constraints are no longer used for the active game map. The active geometry has been rebuilt as a freeform connected layout with new room walls, dedicated corridor doors, corridor openings, and an explicit circulation graph.

The earlier anomaly counts and wall IDs below are retained only as historical provenance. They do not describe the active geometry and should not be used as a current repair checklist.

## Active geometry status

- 112 room annotations.
- 448 room wall records.
- 112 dedicated corridor doors.
- 33 corridor/open-use zones.
- 145 circulation nodes and 162 graph edges.
- Each room door is placed on its corridor-facing bottom wall.
- Each door has a matching opening in that wall.
- Each door opens directly into a corridor.
- The circulation graph is connected on each floor.
- Tiled wall geometry is split around openings, and the Godot viewer draws wall segments with door gaps.

The active geometry is a game-map layout in uncalibrated design units, not an architectural or construction plan. See `PROTOTYPE_COMPLETION_HANDOFF.md` for current implementation and validation details.
