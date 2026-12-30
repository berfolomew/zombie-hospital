# Geometry review notes — preserved source warnings

**Status:** Findings documented; source geometry has not been modified.  
**Authority:** The three existing `*_geometry.json` files remain unchanged. These findings are not permission to repair the source geometry without owner review.

## Duplicate opening records

The static validator found exact duplicate `{center, width}` opening entries repeated within the same wall record:

| Geometry file | Duplicate opening records |
|---|---:|
| Clinical / Diagnostic | 48 |
| Outpatient Clinic | 67 |
| Inpatient Rehabilitation | 56 |
| **Total** | **171** |

Examples include:
- Clinical: `wall_normal_ward_804_1_s`, opening center 89.38, width 1.5.
- Outpatient: `wall_doctor_s_office_nw_1_s`, opening center 9.28, width 1.5.
- Rehabilitation: `wall_four_patient_room_nw_1_s`, opening center 11.95, width 1.5.

The validator counts exact repeated opening values on a single wall. It does not deduplicate or delete them.

## Outpatient openings extending beyond their wall segments

Twelve opening records in two outpatient room groups extend beyond the segment length. The affected walls have a 1.8-unit opening assigned to either a 0.06-unit horizontal segment or an opening centered exactly at a vertical segment endpoint.

| Wall ID | Segment span | Opening center | Opening width |
|---|---:|---:|---:|
| `wall_exam_east_side_31_n` | 0.06 | 89.52 | 1.8 |
| `wall_exam_east_side_31_s` | 0.06 | 89.52 | 1.8 |
| `wall_exam_east_side_31_e` | 7.05 | 10.46 | 1.8 |
| `wall_exam_east_side_31_e` | 7.05 | 17.51 | 1.8 |
| `wall_exam_east_side_31_w` | 7.05 | 10.46 | 1.8 |
| `wall_exam_east_side_31_w` | 7.05 | 17.51 | 1.8 |
| `wall_exam_east_lower_1_34_n` | 0.06 | 89.52 | 1.8 |
| `wall_exam_east_lower_1_34_s` | 0.06 | 89.52 | 1.8 |
| `wall_exam_east_lower_1_34_e` | 6.94 | 37.90 | 1.8 |
| `wall_exam_east_lower_1_34_e` | 6.94 | 44.84 | 1.8 |
| `wall_exam_east_lower_1_34_w` | 6.94 | 37.90 | 1.8 |
| `wall_exam_east_lower_1_34_w` | 6.94 | 44.84 | 1.8 |

The two room groups are `exam_east_side_31` and `exam_east_lower_1_34`. Their narrow horizontal wall segments and endpoint-centered vertical openings require review against the source plan. No coordinates or openings were changed.

## Impact and handling

- These warnings do not invalidate the 95-room/757-instance furnishing baseline or the catalogue/profile/component cross-references.
- The prototype must not use these affected wall/door records as proof of collision-safe placement.
- Geometry remains tagged `abstract_feet` and is not calibrated to physical dimensions.
- The Python validator reports these findings as warnings, not silent repairs or invented corrections.
- The room/furnishing viewer currently uses room outlines and authored normalized furnishing anchors/footprints; it does not use wall openings for collision placement.

## Recommended owner review

Compare the listed wall segments/openings with the original floor-plan source. Decide whether duplicate entries are accidental duplication and whether the narrow wall segments should be corrected or whether the opening representation is using an undocumented convention. Only after that decision should the authoritative geometry JSON be changed.
