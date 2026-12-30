# Prototype Completion Handoff — Ziva Execution Contract

**Target branch:** `repair-v0-7-foundation`  
**Purpose:** Complete a usable Godot 4.8 map/furnishing generator prototype in this branch. This document supersedes the earlier implementation hold for the limited prototype scope below. It does not authorize a production game or changes to `main`.

## 1. Required prototype outcome

Deliver a working Godot project that can:

1. Load and display each of the three existing floor templates.
2. Display the source plan and room annotations/geometry in a useful inspection view.
3. Reproduce the authored furnishing baseline exactly (room assignment, object identity, instance identity, normalized position, rotation and placement class).
4. Generate a repeatable variant from a user-entered seed without mutating the authored baseline.
5. Apply only generation operations that can be supported by available data. Report skipped/blocked operations explicitly; never silently invent coordinates or claim unsupported collision certainty.
6. Export/save a generated result and a machine-readable generation report.
7. Provide a simple UI to choose template, seed, baseline/generated preview, and regenerate.

A small, clear editor/tool scene is sufficient. Do not build combat, zombies, player movement, pathfinding, campaign systems, or a complete game.

## 2. Authoritative data and preservation

Use these authorities exactly as documented in `OBJECT_GENERATION_SPEC.md` and `GENERATOR_SPEC.md`:

- `objects.json`: catalogue IDs, descriptions, component data, placement classification and footprints.
- `room_furnishing_manifest.json`: immutable authored baseline (95 rooms, 757 instances).
- The three `*_geometry.json` files: room identity and current abstract geometry.
- `floor_templates.json`, TMJ maps, images and SVG previews: supporting display/reference assets, not replacements for the authoritative baseline or geometry.
- `object_generation_profiles.json`: per-object generation profile source. Null/unapproved values are not approved probabilities.

Do not overwrite authored baseline data, catalogue descriptions, component mappings, room IDs, source images, or source geometry. Do not use historical v0.6 randomizer values as approved defaults.

## 3. Handling unresolved generation parameters

The prototype must not be blocked from demonstrating baseline loading, rendering, seed handling, serialization, and deterministic output just because owner-approved population parameters are incomplete.

Where an actual optional population/condition/relocation operation needs a missing value, use one of these approaches:

- Prefer a clearly labelled **prototype-only configuration layer**, separate from canonical profile JSON, with conservative documented defaults and a visible “PROVISIONAL — NOT OWNER APPROVED” indicator; or
- Fail closed for that operation and record the exact missing parameter in the report.

Do not silently fill nulls in canonical profiles. Do not present provisional settings as final design. Keep object-specific population, placement and condition rules independent. Room type may modify an object's condition distribution; do not use one universal condition ratio. A missing room classification remains unknown unless the mapping is supported by existing authored evidence.

## 4. Placement and geometry rules

- Tactical grid: 2 ft × 2 ft; standing character 1×1; standard hospital bed 2×4. Round physical dimensions up independently per axis when dimensions are supported.
- Geometry tagged `abstract_feet` is uncalibrated. Never divide it by two or claim it establishes tactical-grid containment.
- Freestanding objects occupy floor space.
- Mounted objects occupy no floor squares while mounted. If a permitted relocation detaches one, it becomes a floor object and must never remount.
- Architectural objects never relocate. Built-in/fixed objects must follow their actual catalogue classification.
- Do not relocate authored baseline instances merely to make a layout look cleaner. Preserve exact baseline as a reproducible mode.
- When geometry is insufficient for a placement guarantee, report `geometry_insufficient` or equivalent rather than inventing a valid placement.

## 5. Map integrity issues to resolve

The previous audit reports identify these specific issues. Verify them in the actual Godot/Tiled environment and fix only what is confirmed:

- The source-plan files were found to contain WebP data despite their former `.jpg` extensions. They have been renamed to `.webp`, with references updated in the prototype, floor-template metadata, and TMJ files. Run a Godot 4.8 editor import and visually verify all three plans and their alignment. Do not reintroduce a mismatched extension or commit generated cache.
- The rehabilitation TMJ map is 112×56 tiles, but its zero-filled placeholder tile layer was 96×56. Resolve the structural mismatch safely in Tiled/Godot; if widening the empty layer, preserve all existing cells and metadata.
- Rehabilitation map width is 1792 px while its source-image layer declares 1536 px. Verify image alignment and canvas intent; do not stretch the source image to fill blank space.
- Previous reports identify 95 baseline rooms with `source_room_type: "unclassified"`. Do not guess classifications. Use known room/profile evidence only when it gives an unambiguous mapping; otherwise preserve unknown and report it.
- Check all project resource paths and ensure all three templates can be loaded in the app.

## 6. Implementation quality

- Use Godot 4.8-compatible GDScript and native Godot UI/2D rendering.
- Keep data loading, generation, rendering, validation and export responsibilities separated.
- Deterministic output: same template + same seed + same settings must reproduce the same result.
- Stage-specific random streams should be independent where practical, based on seed/template/room/object/stage identity.
- Provide visible errors and actionable reports instead of crashes or silent fallbacks.
- Include automated validation for JSON parsing, unique IDs, cross-references, template/room correspondence, baseline counts and exact baseline preservation.
- Include a deterministic regression test that runs the same seed twice and compares normalized output.
- Do not commit `.godot/`, imported cache, temporary exports, or machine-specific absolute paths.

## 7. Definition of done

The prototype is complete only when Ziva has:

- Opened the project in Godot 4.8 and completed a clean editor import.
- Launched the prototype scene successfully.
- Loaded and previewed all three floor templates.
- Reproduced the authored baseline with exact identity/count/position/rotation preservation.
- Demonstrated deterministic seed output.
- Demonstrated at least one safe procedural generation path using isolated provisional settings **or** clearly shown blocked-stage reporting where required data is absent.
- Saved/exported a result and report.
- Run the automated validator and regression tests successfully.
- Fixed the confirmed rehabilitation layer-width inconsistency and verified image-layer alignment.
- Written a concise completion report listing exact commands/tests, results, remaining limitations, provisional settings and changed files.

If a physical device or tool is unavailable, state the exact unperformed check. Do not call a blocked check passed.

## 8. Git and scope

Work only on `repair-v0-7-foundation`. Confirm the real checked-out branch and working-tree state before editing. Preserve existing user changes. Commit coherent prototype changes to this branch. Do not merge, rebase onto, or push changes to `main`; do not open or merge a pull request. Do not spend this assignment on another broad audit: use the existing Pass 01–03 reports as known evidence, verify only what is needed to implement and test the prototype.

## 9. Final response

Return the project launch instructions, controls, test results, commit SHA, changed-file summary, and any remaining limitations. Distinguish actual Godot/runtime results from static inspection.