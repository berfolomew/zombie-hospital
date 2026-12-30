# Base-map validation and acceptance review

**Current result: OWNER-APPROVED BASE MAPS; MILESTONE 1 ACCEPTED.**

The three authored maps pass the available automated data and runtime checks. The owner has now explicitly approved the three populated base maps, following visual review (owner statement: “Maps look great”) and confirmation of their object populations. This records final owner acceptance of Milestone 1.

## Governing scope

The three maps remain fixed authored layouts. No procedural map/room/furnishing generation or random spawning was added. The authored manifest, geometry, object inventory, component definitions, room functions, and room layouts remain the baseline. Catalogue placement is unrestricted by room identity/type, home-room affinity, corridor/open-area identity, or within-room zones; applicable footprint-fit and explicit overlap/stacking rules remain in force.

## Expected accounting

| Floor | Rooms | Room objects | Separate corridor/open-area fixtures | Display combined |
|---|---:|---:|---:|---:|
| Clinical and diagnostic | 37 | 259 | 29 | 288 |
| Outpatient clinic | 44 | 274 | 8 | 282 |
| Inpatient rehabilitation | 29 | 389 | 8 | 397 |
| **Total** | **110** | **922** | **45** | **967** |

## Verification evidence

| Category | Result | Evidence |
|---|---|---|
| Branch identity | VERIFIED | GitHub branch `repair-v0-7-foundation` currently points to `7de68c83e09ebcc4ae6ea2d3681e847fbb22041a`. This is a documentation-only follow-up to the validated source/data commit `4526ec0f79378c75c8256e541e07163c2aa4e59b`. |
| Python data validator | PASS | [GitHub Actions run 52699002104](https://github.com/berfolomew/zombie-hospital/actions/runs/52699002104), on source/data commit `4526ec0f79378c75c8256e541e07163c2aa4e59b`; the current branch head is a subsequent documentation-only commit. Executed `python completed_v0_7/validate_prototype_data.py`; reported 3 maps checked, 110 rooms, 922 baseline room instances, 45 corridor fixtures, 139 catalogue objects, 40 components, no geometry warnings, and status PASS. |
| Godot runtime smoke test | PASS | [GitHub Actions run 52698998575](https://github.com/berfolomew/zombie-hospital/actions/runs/52698998575), on parent SHA `92fbcf4f690b75f4b54f6bb887db2c3c3a90eea1`. Godot 4.8 imported resources, launched the project, and executed `completed_v0_7/prototype_smoke_test.gd`, which printed `PROTOTYPE SMOKE TEST: PASS`. The only subsequent commit before the current branch head added manual dispatch to the data-validation workflow; it did not change prototype/test source. |
| Three-map runtime coverage | PASS within smoke-test scope | The smoke test loads all three templates and checks room counts 37/44/29; combined object counts 288/282/397; room-only counts 259/274/389; corridor fixture counts 29/8/8; corridor and door records; source texture loading and expected source-image dimensions; room selection/inspector updates; zoom and fit-view behavior. |
| Source preservation during test | PASS within smoke-test scope | The smoke test compares the in-memory manifest with its baseline snapshot after each template test. |
| Authored-baseline export | PASS within smoke-test scope | The smoke test exports the clinical/diagnostic authored baseline and checks that JSON/report files exist, the JSON parses, the export contains 288 existing object instances, and mode is `authored_baseline`. |
| Repeated export equivalence | NOT TESTED | The current smoke test performs one export and does not compare two exports byte-for-byte or structurally. Do not claim repeat-export equivalence. |
| Visual inspection and owner approval | COMPLETE — OWNER APPROVED | Owner visually reviewed the maps and stated “Maps look great,” then explicitly confirmed: “Then I officially approve.” This is recorded as approval of all three populated authored base maps. |
| Local worktree state | NOT VERIFIED | GitHub confirms the remote branch and commit. It cannot establish whether a separate local checkout has uncommitted changes. |

## Owner decisions kept visible

These are known design/definition questions, not newly discovered automated test failures:
- Gym and central sterile processing locations/layout remain unresolved.
- Group Patient Room function/capacity remains unresolved.
- DEL MEDICAL FWFC footprint remains provisional pending a dimensioned drawing.
- `EXPL. RM` storage interpretation is documented, but the abbreviation remains unresolved.
- Geometry remains abstract/un-calibrated (`abstract_feet`); no physical-dimension or collision-safety certification is claimed.
- Interactive unrestricted build-mode editing is not implemented.

## Acceptance decision

**Milestone 1 — three authored base maps: ACCEPTED by the owner.** The owner explicitly approved all three populated base maps after saying they looked great and confirming the object populations. Automated data validation and the three-map Godot smoke test also pass within their documented scopes.

This acceptance closes the base-map milestone. It does not itself authorize implementation of a randomizer. Any next phase must retain the approved authored maps and existing object inventories as its source baseline, and must follow the governing design boundary above. No procedural room generation, furnishing population, or random object spawning is authorized.
