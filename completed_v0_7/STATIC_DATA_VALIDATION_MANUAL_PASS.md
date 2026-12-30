# Static and Automated Validation — Prototype Build Pass

**Scope:** Independent static checks of authored data plus automated Godot 4.8 headless import and smoke tests. These checks do not replace human visual inspection or physical-device testing.

## Static data results

| Check | Result |
|---|---:|
| Catalogue objects | 130 |
| Unique catalogue IDs | 130 |
| Component library records | 40 |
| Unique component IDs | 40 |
| Generation profiles | 130 |
| Unique profile IDs | 130 |
| Catalogue/profile ID correspondence | Exact |
| Missing component references | 0 |
| Manifest rooms | 95 |
| Baseline furnishing instances | 757 |
| Duplicate baseline instance IDs | 0 |
| Invalid normalized anchors | 0 |
| Missing/non-finite rotations | 0 |
| Invalid normalized footprints | 0 |
| Manifest room IDs missing from geometry | 0 |
| Duplicate geometry room IDs | 0 |
| TMJ maps checked | 3 |

## Per-template totals

| Template | Rooms | Baseline instances |
|---|---:|---:|
| Clinical / Diagnostic | 30 | 221 |
| Outpatient Clinic | 36 | 222 |
| Inpatient Rehabilitation | 29 | 314 |
| **Total** | **95** | **757** |

## Geometry warnings retained for owner review

The validator found the following source-data issues. They were not edited because source geometry preservation is required:

- Clinical/diagnostic: 48 exact duplicate opening records.
- Outpatient: 67 exact duplicate opening records.
- Rehabilitation: 56 exact duplicate opening records.
- Outpatient: 12 opening spans extend beyond their very short wall segments. The affected wall segments are approximately 0.06 abstract units long while the openings are 1.8 units wide.

These warnings do not invalidate catalogue, baseline, room-reference, or TMJ structural checks, but they mean the current geometry must not be treated as verified door/wall collision geometry.

## Source image correction

The three source-plan files contained WebP data despite having `.jpg` extensions. They were renamed to `.webp`; the prototype script, floor-template metadata, and TMJ image-layer references were updated. Old `.jpg` files and stale `.jpg.import` metadata were removed.

The map viewer aligns each source image to the TMJ image-layer origin using the established 16 source pixels per map unit. It preserves the rehabilitation plan's 1536-pixel source width within the 1792-pixel map canvas instead of centering or stretching it. Human visual confirmation is still recommended.

## Automated validation

Two GitHub Actions workflows are now configured on `repair-v0-7-foundation`:

1. `prototype-data-validation.yml` runs the Python validator against JSON data, catalogue/profile/component references, baseline fields, geometry records, TMJ dimensions, and image-layer file references/signatures.
2. `prototype-godot-smoke.yml` installs Godot 4.8, performs a headless editor import, and runs `prototype_smoke_test.gd`.

The static validator completed with **PASS** and reported the geometry warnings above.

The Godot 4.8 headless smoke test completed with **PASS**. It verified:
- Scene load and UI construction.
- All three templates and their room/instance counts.
- Successful loading of all three WebP source plans.
- Programmatic room selection and room-inspector update.
- Zoom and Fit Map reset behavior.
- Repeatable blocked-seed output and unchanged baseline.
- JSON result and report export.

The CI workflow temporarily moves the optional Ziva GDExtension descriptor files outside the project because their compiled binaries are not part of the repository checkout. This does not modify the user's local Ziva installation.

## Remaining work

- Human visual inspection of the map at normal display sizes, including footprint overlays and source-plan alignment.
- Physical tablet/device usability check.
- Owner review of duplicate and out-of-wall opening warnings.
- Procedural population, placement, condition, pose, and relocation remain blocked until the missing owner-approved rules and geometry confidence are supplied.

**Assessment:** The repository-side prototype and automated headless checks pass. This is not yet a fully approved procedural generator, and the geometry warnings remain visible rather than silently repaired.
