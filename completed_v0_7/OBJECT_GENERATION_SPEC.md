# Object Generation Specification — v0.7 review package

**Status: design complete; parameter approval required. Implementation hold remains in force.** This specification supersedes the inherited randomization approach. It does not authorize a generator implementation.

## Authority and input separation

- `objects.json` is the authority for stable object identity, source description, original component-part descriptions, component assignments, placement classification, and provisional tactical footprint.
- `component_library.json` supplies generalized component classes only. It must not replace or erase each object's authored `component_parts` descriptions.
- `room_furnishing_manifest.json` is the exact authored baseline: its 827 room records and authored positions/rotations are not generated population.
- `*_geometry.json` is the current room/relationship geometry source, using abstract design units. `floor_templates.json`, `template_index.json`, and TMJ annotations are cross-check/reference assets, not replacements for geometry or baseline.
- `random_placer_config.json` is retained as v0.6 source evidence only. Its inherited numeric tuning is not approved. This package's normative rules are below; old numeric probabilities must not be consumed as defaults.

Corridor and open-use-area furnishing records are separately authored using `corridor_id` and absolute `world_position` anchors. They are not room-local population and are not altered by future room-local generation unless a separate corridor policy is explicitly approved.

## Owner-approved unrestricted map placement

Every catalogue object is eligible to be placed on every square of every map. No object is restricted by its `home_room`, room type, room identity, corridor/open-use-area identity, or a predefined zone within a room. `home_room` and room labels are descriptive hints only. The baseline furnishing positions are starting arrangements, not reserved slots or permanent placements. All four cardinal rotations are available. Catalogue objects previously classified as built-in, wall-mounted, ceiling-mounted, variable-mounted, or architectural are not location-locked in build mode; they can be placed anywhere as map objects, and mounted items may be placed in a detached floor state when no mounting surface is available.

Placement must enumerate the full map-square domain. The only remaining destination checks are map bounds, whether the object's footprint fits, and explicit overlap/stacking rules. A room-type mismatch or room-local zone mismatch must never block placement. Do not invent random movement or population probabilities. The authoritative policy is `map_placement_policy.json`.

## Four independent stages

1. **Population** decides whether/how many non-baseline instances are generated in each eligible room. It must not modify baseline records.
2. **Placement** picks legal anchor/zone/orientation according to per-object rules and geometry confidence. A failed placement is reported, never silently forced.
3. **Condition** samples physical condition from an object-specific distribution with room-type and event modifiers.
4. **Relocation and pose** are separate transformations of existing instances. A displaced pose does not change room. Relocation does not itself change condition.

All stages use independent deterministic substreams derived from `(run_seed, template_id, room_id, object_id, instance_ordinal, stage_id)` so adding a draw in one stage does not perturb the others.

## Required per-object profile

The v0.7 generation profile is keyed by every extant `object_id`; no generic fallback is permitted. Each record must provide:

- `eligibility`: all objects use an explicit wildcard (`["*"]`). Home-room affinity is descriptive and never restricts placement.
- `population`: `required|optional|not_generated`, relative room-local spawn weight, integer minimum/maximum, and constraint notes. Weight is relative only among eligible candidates and is not a probability.
- `placement`: `allowed_zones=["any_map_square"]`, `anchor_modes=["any_grid_square"]`, cardinal rotations `[0,90,180,270]`, no room/zone restrictions, and footprint/overlap handling only. Mounting class cannot restrict the object's map location; mounted objects may be placed detached.
- `condition_profile`: categorical normalized base weights for `normal`, `damaged`, `torn_apart_1`, `torn_apart_2`, `destroyed`; a normalized displaced-pose weight or `not_applicable`; and notes.
- `relocation`: `never|eligible|mounted_detach_only`, owner-approved probability or `null` (unapproved), destination eligibility, and constraints.

Profiles with unresolved weights must retain explicit `null`/`owner_decision_required`; an implementation must fail closed rather than invent a number. This is a complete schema contract, not a claim that absent owner-authored probabilities have been determined. Per-object weights must be independently editable.

## Modifiers and normalization

Room-type and event modifiers are multiplicative nonnegative factors keyed by condition/event and profile category. Do not overwrite base profiles. For each outcome `i`, compute `raw_i = base_i * room_factor_i * event_factor_i`; normalize by the positive sum. Zero sum is an invalid configuration. Every base distribution must contain the full applicable outcome set, finite nonnegative values, and sum to 1 within 1e-9. Modifiers are factors, not probabilities. Displaced pose is sampled separately from damage condition and may be inapplicable for architectural objects. Event definitions and their numeric modifiers remain owner decisions until authored.

## Placement semantics

- Freestanding objects use floor occupancy and collision footprints.
- Built-in and architectural catalogue objects are not location-locked in build mode. Their baseline coordinates are not permanent; they can be repositioned like other map objects.
- Wall-/ceiling-/variable-mounted objects may be placed anywhere in detached floor state. Mounting is an optional state, never a location eligibility requirement. Their map placement is not restricted to a wall or ceiling.
- Architectural catalogue objects are not locked to their original map coordinates in build mode. Their placement is subject to the same map-wide destination rule.
- Fixed floor fixtures/building systems do not relocate unless their actual catalogue mounting classification permits detach-on-relocation.
- Position must be any square in the full map-space domain. Do not require room containment, permitted room zone, or a matching room type. Apply only map-boundary, footprint-fit, and explicit overlap/stacking checks. Current abstract geometry does not certify calibrated square-by-square fit.

## Footprints and geometry

One tactical square is 2 ft x 2 ft; a standing character occupies 1x1; a standard hospital bed is 2x4. Convert supported physical dimensions by rounding up on each axis. Current object dimensions are provisional estimates, not confirmed measurements. Mounted footprints apply only after detachment. Geometry values are abstract_feet and are not calibrated physical feet; never divide them by two to obtain grid cells.

## Baseline guarantee

Baseline instantiation is exact reproduction, including IDs, object IDs, room IDs, positions, and rotations. Population excludes baseline counts unless a future explicit policy says otherwise. Baseline anomalies are reported, not repaired. Architectural and mounted behavior is determined by catalogue classification, not inherited mobility classes.

## Acceptance criteria

A future implementation must validate all profiles and references, reject missing/duplicate object profiles, prove deterministic output for equal seeds, separately test the four stages, preserve the authored baseline, record blocked placement/relocation outcomes, prove mounted detachment and permanent no-remount behavior, prove zero architectural relocation, and include tests for modifiers/normalization and unknown geometry. No such runtime implementation is authorized by this assignment.