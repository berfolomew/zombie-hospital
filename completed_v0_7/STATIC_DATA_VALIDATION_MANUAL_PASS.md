# Static Data Validation — Manual Prototype Correction Pass

**Scope:** Static inspection of the current repair-v0-7-foundation data files and manual review of prototype scripts. This report does not claim Godot runtime or Tiled visual validation.

## Results

| Check | Result |
|---|---:|
| Catalogue objects | 130 |
| Unique catalogue IDs | 130 |
| Component library records | 40 |
| Unique component IDs | 40 |
| Generation profiles | 130 |
| Unique profile IDs | 130 |
| Catalogue/profile ID correspondence | Exact |
| Missing component references (component_ids and component_parts) | 0 |
| Manifest rooms | 95 |
| Baseline furnishing instances | 757 |
| Duplicate baseline instance IDs | 0 |
| Missing / invalid normalized anchors | 0 |
| Missing / non-finite rotation_deg values | 0 |
| Missing / invalid normalized footprints | 0 |
| Manifest room IDs missing from matching geometry | 0 |
| Duplicate geometry room IDs | 0 |

## Per-template totals

| Template | Rooms | Baseline instances |
|---|---:|---:|
| Clinical / Diagnostic | 30 | 221 |
| Outpatient Clinic | 36 | 222 |
| Inpatient Rehabilitation | 29 | 314 |
| **Total** | **95** | **757** |

## Manual code corrections

1. Removed the provisional population sampler because its use of home_room versus furnishing_profile_id was not an approved eligibility rule and its 0.12 sampling rate was invented.
2. Generation now reports a blocked baseline-only result until eligibility, population and placement rules are approved.
3. Baseline integrity now uses a SHA-256 digest of the complete parsed manifest and a deep snapshot comparison before generation.
4. Runtime validation now checks duplicate catalogue IDs, profile ID correspondence, component references, duplicate or empty baseline instance IDs, normalized anchor bounds, numeric finite rotations, positive normalized footprints, placement class presence, baseline object references, room/geometry correspondence, room object counts and aggregate totals.
5. Export labels distinguish a blocked baseline from an actual generated variant.
6. The map viewer distinguishes any explicitly tagged prototype-only marker from authored baseline markers.

## Additional baseline-field inspection

All 757 baseline instances have normalized x/y anchors within [0, 1], a finite `rotation_deg`, and positive numeric normalized footprint width/height. Rotation values currently present are 0° (582), 90° (72), 180° (48), and 270° (55). These are static source-data checks; the viewer currently renders anchor markers rather than rotated footprint shapes.

## Remaining work

- Godot 4.8 import/runtime verification is not available through the GitHub repository interface used for this correction pass.
- JPEG import metadata still needs a real Godot editor reimport and visual inspection.
- The rehabilitation TMJ tile layer has 112 × 56 dimensions in the current branch, but visual Tiled verification remains outstanding.
- The rehabilitation canvas/source image width discrepancy remains unresolved pending inspection of source-image alignment and intended canvas extent.
- No procedural additions are generated. This is intentional until the owner-approved generation rules exist.
- Export, all-template runtime display, and runtime regression tests remain unverified.

**Assessment:** Static data integrity checks pass for the listed checks. The prototype is safer and has stronger baseline validation, but it is not yet accepted as a functioning procedural generator.
