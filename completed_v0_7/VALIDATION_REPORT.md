# Validation report — v0.7 foundation audit

## Status: NOT ACCEPTED / machine validation incomplete

This report distinguishes inspection from executable validation. The environment provides Godot editor tools, but no shell Python/Node runtime; project JSON files are too large for reliable whole-file reconstruction from the line-limited editor read output. No project test runner, JSON schema validator, or successful automated cross-file run was available. Therefore this package does **not** claim all JSON files parse or all cross-references pass.

## Inventory and inspected facts

- Root project inventory: 40 matched files, including project settings, docs, JSON data, three TMJ maps, three geometry JSON files, three source JPGs, three architectural preview SVGs, import metadata, icon, and Addons directory.
- Godot config inspected: Godot feature string 4.8, mobile renderer; no game scene, scripts, or autoloads identified in the inventory.
- Existing documentation declares 130 catalogue objects, 757 furnishing records, 95 rooms, and template room counts 30/36/29. These were not independently recounted by executable validator in this session.
- `random_placer_config.json` contains inherited probability values and mobility-class configuration; v0.7 specifications explicitly mark them non-authoritative/unapproved.
- Geometry files declare units `abstract_feet`; no conversion to tactical cells is valid.
- README and project files show root-level map/source asset layout; some index/documentation paths refer to `MapTemplates/` and `References/`, requiring path-consistency review.

## Risks / data concerns requiring validation

1. Some manifest `source_room_type` entries appear `unclassified` while `furnishing_profile_id` is specific. Clarify field semantics and room-type authority.
2. Manifest/profile inventories and room-by-room object counts need exact automated reconciliation.
3. TMJ references may not match actual root-level source-image paths; verify all relative paths in a Tiled-compatible consumer.
4. Geometry includes potential duplicated or suspicious wall opening records and needs structural uniqueness/coordinate sanity checks; no automatic correction made.
5. Object population/placement/condition defaults do not exist for every object. v0.7 architecture requires them, but approved numeric profiles cannot be invented; null/unapproved values block generation.
6. Full JSON syntax, duplicate IDs, reference completeness, normalized probabilities, geometry validity, and baseline exact preservation need execution by an independent validator before acceptance.

## Acceptance gates

- Parse every JSON/TMJ file and validate required fields.
- Reconcile all 130 object IDs and component references; verify every manifest record and unique instance ID.
- Verify exactly 757 records and 95 rooms with per-template 30/36/29 counts and compare authored positions/rotations to source copies.
- Verify room IDs against each geometry; inspect duplicate/missing IDs, adjacency and openings.
- Verify all profile distributions and modifier math after owner-approved profiles exist.
- Verify all image/map/index links and inspect visual assets; no collision authority is inferred from previews.
- Obtain owner decisions listed in `CHANGE_REPORT_v0_7.md`; keep implementation hold until accepted.

No actual runtime tests were run. No generator or game was implemented.

## Repair-pass checks — 2026-12-29

### Completed checks

- Re-read and parsed the source `objects.json` as JSON through the repository file content. It contains 130 object records.
- Created `object_generation_profiles.json` with 130 profile records generated from those catalogue records.
- Verified during creation that each profile was emitted from one catalogue record, in catalogue order, with the same `object_id`; no synthetic object IDs were introduced.
- Replaced the contaminated package README with project-specific documentation.
- Removed the false appearance of certainty around the copied-file count: the manifest now records the historical 32-versus-37 discrepancy as unreconciled.

### Still not verified

- Broader schema validation remains outstanding. The committed profile file was independently re-fetched and parsed; it contains 130 profiles matching all 130 catalogue IDs, with zero missing, extra, or duplicate IDs. The repaired README was re-fetched and checked to contain no Ziva marketing/install text.
- Recursive package inventory and reconciliation of total/copied file counts.
- Parsing and schema validation of every JSON and TMJ file.
- Exact source-copy hashes, baseline counts/room counts, geometry-reference integrity, TMJ asset paths, and visual asset checks.
- Probability normalization and modifier tests; these cannot pass until owner-approved numeric profiles exist.
- Godot runtime or generator tests.

**Result:** targeted documentation and profile-coverage repairs have been committed to the repair branch, but v0.7 remains **NOT ACCEPTED**. No generator implementation was performed.
