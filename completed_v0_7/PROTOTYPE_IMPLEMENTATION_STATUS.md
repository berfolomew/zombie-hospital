# Prototype implementation status — manual correction pass

## Changes made

- Removed the unsupported provisional population algorithm that treated catalogue `home_room` affinity as equivalent to manifest `furnishing_profile_id` and used an invented 0.12 sampling probability.
- Generation now fails closed: it accepts the seed, preserves and displays the authored baseline, emits no unsupported additions, and labels the result as a blocked baseline rather than a generated variant.
- Replaced the partial baseline fingerprint with a SHA-256 digest of the complete parsed furnishing manifest.
- Captured a deep baseline snapshot after loading and cancel generation if the in-memory manifest differs from that snapshot.
- Expanded static/runtime validation to check component IDs and object component references, duplicate catalogue IDs, missing/extra profile IDs, duplicate baseline instance IDs, baseline object references, room-to-geometry references, room object counts, and aggregate counts.
- Updated export mode/status wording to avoid describing a no-addition result as a generated variant.
- Updated the map viewer marker rendering so any explicitly tagged prototype-only marker is visually distinguishable.
- Updated this README to describe actual current behavior rather than the removed provisional sampler.

## Independent static data validation

The current branch data was parsed and checked outside Godot:

- 130 catalogue records; 130 unique IDs.
- 40 component records; 40 unique IDs.
- 130 generation profiles; 130 unique profile IDs, exact catalogue/profile ID correspondence.
- No missing component references in either `component_ids` or `component_parts`.
- 95 manifest rooms and 757 furnishing instances.
- No duplicate baseline instance IDs.
- Every manifest room ID resolves to a room in its corresponding geometry file.
- Per-template baseline totals: clinical/diagnostic 30 rooms / 221 instances; outpatient 36 / 222; rehabilitation 29 / 314.
- No duplicate geometry room IDs found.

These are static data checks, not Godot runtime tests.

## Still unverified / blocked

- Godot 4.8 editor import and reliable runtime launch.
- JPEG import validity and visual alignment for all three floorplans.
- All-three-template runtime preview.
- Actual export operation and inspection of generated files.
- Runtime deterministic regression. Since population is deliberately blocked, there is no procedural output to claim deterministic generation for.
- Tiled visual validation of the rehabilitation map's 112 × 56 empty tile layer and 1536 px source image within the 1792 px canvas.

## Important limitation

The prototype is now safer and its baseline/data checks are stronger, but it is **not a completed procedural map generator**. Population, placement, condition and relocation remain blocked pending owner-approved rules and adequate geometry. No unsupported defaults were added to canonical data.
