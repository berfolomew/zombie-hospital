# Base-map validation and acceptance review

**Result: NOT ACCEPTED — verification is incomplete.** The user-specified accounting is now reflected consistently in source expectations and summary documentation, but the authoritative data validator, runtime smoke test, complete three-floor visual review, Git state, and workflow results could not be verified in this environment.

## Governing scope

The three maps remain fixed authored layouts. No procedural map/room/furnishing generation or random spawning was added. No manifest, geometry, object inventory, component definition, room function, or authored room layout was changed. Catalogue placement remains unrestricted by room identity/type. Geometry remains `abstract_feet`.

## Expected accounting

| Floor | Rooms | Room objects | Separate corridor/open-area fixtures | Display combined |
|---|---:|---:|---:|---:|
| Clinical and diagnostic | 37 | 259 | 29 | 288 |
| Outpatient clinic | 44 | 274 | 8 | 282 |
| Inpatient rehabilitation | 29 | 389 | 8 | 397 |
| **Total** | **110** | **922** | **45** | **967** |

These counts reflect the requested distinction between `rooms[].objects` and separate corridor fixture records. Source-side expectations/documentation are aligned to those numbers; no executable recount has been completed here.

## Verification status

| Category | Result | Evidence |
|---|---|---|
| Git branch, sync commit, worktree, commit | UNVERIFIED | Retried `git branch --show-current; git rev-parse HEAD; git status --short --branch`; shell reports `git: inaccessible or not found`. Branch/HEAD/worktree comparison against `409f540a26865dbe5bf507e628c318311daebc8a` and commit creation cannot be confirmed. |
| Python validator and automated smoke test | UNVERIFIED | Retried `python3 completed_v0_7/validate_prototype_data.py` and the smoke-test invocation; shell reports `python3: inaccessible or not found`. The smoke test is GDScript and was not run by that command. |
| Godot launch / runtime internal check | PARTIAL PASS; smoke suite UNVERIFIED | Latest `run_scene` successfully displayed clinical/diagnostic (37 rooms, 288 combined objects); runtime internal data validation showed PASS and source image reported loaded. It emitted Ziva duplicate-plugin registration errors plus non-fatal GDScript warnings. An earlier run timed out. Automated `prototype_smoke_test.gd` was not executed; no export round-trip/repeat comparison verified. |
| Visual floor inspection | UNVERIFIED | Clinical/diagnostic only was captured in a live run and appeared rendered with labels, room boundaries, corridors, furnishings, and runtime PASS; dense labels are small at fit scale. Attempts to select outpatient via automated input did not change the selector. Outpatient and rehabilitation have not been visually verified. |
| GitHub Actions results | UNVERIFIED | Workflow definition exists at `.github/workflows/prototype-godot-smoke.yml`; `web_fetch` was refused because this account lacks Pro/Ultra and shell has no curl. No run link/status is claimed. |
| WebP references/import setup | SOURCE-VERIFIED ONLY | Prototype points to three `.webp` sources; each has a Godot texture `.import` file. Runtime loading/import is not verified. Original JPEG comparison/cross-reference was not completed. |
| Data content, catalogue, components, reuse groups | NOT EXECUTED | Historical documents state 139 catalogue types, 40 components, 18 exact reuse groups covering 78 rooms. No fresh executable count/check was possible. |

## Repairs and edits in this review

- Repaired the prototype baseline-button callback and `map_view.gd` room footprint variable scope after Godot diagnostics.
- Aligned prototype, Python validator, and smoke-test expectations with room-only counts 259/274/389; combined viewer counts 288/282/397; and corridor counts 29/8/8.
- Updated prototype README, implementation status, geometry review notes, change report, and validation report to distinguish 922 room objects from 45 separate fixtures (967 records combined).
- Added this report. No commit was created.

## Owner decisions kept visible

- Gym and central sterile processing locations/layout remain unresolved.
- Group Patient Room function/capacity remains unresolved.
- DEL MEDICAL FWFC footprint remains provisional pending a dimensioned drawing.
- `EXPL. RM` storage interpretation remains as documented, with abbreviation unresolved.
- Geometry is not physically calibrated.
- Interactive unrestricted build mode is not implemented.

## Acceptance recommendation

Do not call the baseline accepted. In a Git/Python/Godot 4.8-capable environment, verify branch and worktree against the stated sync commit; run the validator and smoke test; resolve any discrepancy from actual manifest data without changing authored maps; render and inspect all three floors and source alignment; inspect Actions run results; then commit verified repairs only on `repair-v0-7-foundation` and report the commit SHA.