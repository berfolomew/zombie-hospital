# Zombie Hospital — v0.7 Data Foundation Review Package

## Purpose

This directory contains a non-destructive review package for the Zombie Hospital project. It documents the proposed object-generation architecture and preserves copies of project source material for review. It is **not** a completed generator, playable game, or owner-approved set of generation parameters.

## Project foundation

The project includes a hospital object catalogue, component classifications, authored room-furnishing baseline, floor/room geometry, floor templates, and map/reference assets. The canonical source files and their meanings are identified in the package documentation.

The current design separates four operations:

1. **Population** — whether and how many additional instances of an object may be generated in a room.
2. **Placement** — legal zones, anchors, rotations, footprints, and spatial constraints.
3. **Condition and pose** — object-specific physical condition and displaced-pose distributions.
4. **Relocation** — movement of existing instances, with distinct rules for freestanding, mounted, built-in, and architectural objects.

The authored baseline is distinct from generated population and must remain unchanged.

## Current known project constraints

- The catalogue is documented as containing 130 objects.
- The authored furnishing baseline is documented as containing 757 instances across 95 rooms.
- The three floor templates are documented as containing 30, 36, and 29 rooms.
- The tactical grid is 2 ft × 2 ft per square. A standing character occupies 1×1 squares; a standard hospital bed occupies 2×4 squares.
- Geometry values marked `abstract_feet` are uncalibrated design units and must not be converted to tactical squares by dividing by two.
- Mounted objects occupy no floor squares while mounted. If an allowed relocation detaches one, it becomes a floor object and must never remount. Architectural objects never relocate.
- Unapproved probabilities and owner decisions must remain explicitly unresolved. No defaults may be fabricated.

These counts are inherited project declarations and are not presented here as independently verified validator results.

## Files to read first

- `OBJECT_GENERATION_SPEC.md` — normative design proposal for the four generation stages and their constraints.
- `object_generation_profiles.json` — one explicit, fail-closed profile placeholder for each catalogue object. Source-derived fields are populated; unresolved generation parameters remain null.
- `DATA_SCHEMA_REFERENCE.md` — core source-file relationships and key fields.
- `GENERATOR_SPEC.md` — inherited generator specification, subject to the v0.7 review status.
- `COMPONENT_SYSTEM.md` — component classification system.
- `FOOTPRINT_AUDIT.md` — footprint assumptions and audit notes.
- `PACKAGE_MANIFEST.json` — package status and preservation targets.
- `CHANGE_REPORT_v0_7.md` — changes and unresolved owner decisions.
- `VALIDATION_REPORT.md` — validation evidence and outstanding acceptance gates.

## Status and limitations

**Status: review only; not accepted; implementation hold remains.**

The presence of a profile record for every catalogue object does not mean that generation is ready. Room eligibility, spawn weights, quantities, legal placement zones, condition distributions, modifiers, and relocation parameters remain owner decisions where not established by authoritative source data. Null fields intentionally block generation.

Automated parsing, cross-file reconciliation, exact preservation verification, and runtime validation must be reported only after they have actually been executed. See `VALIDATION_REPORT.md` for the current evidence and remaining work.

## Preservation

This package is intended to remain separate from the original project source. Do not overwrite the v0.6 source files while reviewing or repairing this package. Any later approved implementation should be a separate, explicitly authorized phase.
