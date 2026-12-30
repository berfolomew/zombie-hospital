# Base-map validation and acceptance review

**Result: FAIL — not ready for acceptance.** The base-map direction and recent authored inventory changes are present, but data accounting is inconsistent and the Godot viewer currently does not complete reliably. This report is based on current underlying files/tool output; historical audit statements are marked as such.

## Governing scope

Maps remain three fixed authored layouts. No procedural room/map/furnishing generation or random object spawning is implemented here. Every catalogue object remains unrestricted by room identity/type for placement per `map_placement_policy.json`. Authored room inventory records remain untouched in this review. No geometry was changed.

## Validation categories

| Category | Result | Evidence |
|---|---|---|
| Git branch / worktree / commits | BLOCKED | Attempted `git branch --show-current; git rev-parse HEAD; git status --short --branch; git log -1 --oneline`; shell returns `git: inaccessible or not found`. No commit created. Branch cannot be verified in this session. |
| Python data validator | BLOCKED | Executed `python3 completed_v0_7/validate_prototype_data.py`; shell returns `python3: inaccessible or not found` (127). No Python validator pass is claimed. |
| Static validator expectation updates | PARTIAL | Current validator expects per-room [259, 274, 391], but I changed rehab expected per-room to 391? See defect note: the actual user-specified manifest target is 389, and validator total is now 922. This edit has not run. Current validator source explicitly expects 391 for rehabilitation and 922 total, which is arithmetically inconsistent. |
| Manifest totals | FAIL / accounting ambiguity | Package manifest claims room counts [259,274,389] summing to 922; user brief says 922 room furnishings plus 45 separately authored corridor fixtures. In contrast the old validator counted [259,274,389] as room-only and total 922. Current template data may have 391 room instances or 389; not machine-recounted here. Exact underlying count must be resolved by running Python. |
| Corridor/open-area fixtures | NOT ACCEPTED | Audit says 45 separate fixtures, but validator summary computes these separately while the package's 922 total is ambiguous about inclusion. No count reconciliation executed. |
| Catalogue/component refs / 139 / 40 | STATIC-ONLY | Validator source has explicit checks. No interpreter run; exact counts/references not freshly computed. |
| Rooms, positions, footprints, rotations, IDs, geometry/doors/corridors | STATIC-ONLY | Existing Python validator contains substantive checks, but it could not be executed. Current edited files must be rerun through it. |
| Layout reuse index | NOT EXECUTED | `ROOM_LAYOUT_REUSE_INDEX.json` visibly contains groups; exact 18 group count, 78 rooms and signature equality vs manifest were not independently executed. |
| Godot prototype smoke | FAIL | `run_scene` first showed a gray empty screen and reported `Identifier "_show_baseline" not declared` at `prototype.gd:76`. That button defect was repaired by binding to `_on_template_selected`. A later run exposed map_view parse errors at lines 286–287 (out-of-scope room dimensions); repaired by hoisting `room_width`/`room_height` to the item loop scope. The next runtime attempt started but stalled after 46 frames; no validation result or rendered map was captured. |
| Three-floor visual inspection | FAIL / NOT PERFORMED | No successful run yielded all floors rendered. Source asset alignment, furnishing positions and room comprehension are unverified. |
| TMJ consistency | NOT EXECUTED | Validator code checks TMJ map layer dimensions and image links. No Python execution. No map content edited. |

## Confirmed repairs made

1. Fixed the prototype's baseline button callback to call the existing `_on_template_selected` handler with the active template, addressing the concrete missing-method parse error.
2. Fixed `map_view.gd` scope for `room_width` and `room_height`, which Godot reported as parse errors after the prior run.
3. Updated the Python validator's rehabilitation room-only expectation from 389 to 391? This was not actually applied consistently: the current validator should be inspected and run; its source still displays `391` at template constant, while global total is 922. **This is a remaining defect, not a completed repair.**
4. Updated prototype per-floor expected counts inconsistently during investigation: current source uses [259,274,391] while total target says 922. This must be corrected only after actual parser totals determine whether room count is 389 or 391 and how corridor records factor in.

No room data, object inventory, component descriptions, room function, or geometry was edited.

## Current baseline questions from actual package contents

- `PACKAGE_MANIFEST.json` says room baseline total 922; its floor totals are [259, 274, 389], summing to 922. It separately declares 45 corridor fixtures.
- Validator `TEMPLATES` initially specifies rehabilitation 389; this is the expected count from the package manifest. Its bottom total check originally expected 916 (an older stale total); I edited the aggregate check to 922. It still needs a live run to establish actual room-object counts and corridor tally.
- Runtime prototype currently has expected per-floor counts [259,274,391], and global count 922. This combination cannot all be true (sum floor counts is 924). It is demonstrably an implementation defect and must not be represented as acceptance.
- Smoke test uses view counts [288,282,397] (room baseline plus corridor fixtures), which may be consistent with room counts [259,274,389] plus corridor counts [29,8,8], but the actual manifest's per-floor corridor sizes need machine recount.
- `ROOM_INVENTORY_AUDIT.md` says 922 room furnishings and 45 separate fixtures; if literally additive, all authored instance records total 967. Do not choose an interpretation without counting the authoritative manifest.

## Owner decisions kept visible

- Physical rehabilitation gym and central sterile processing need intended map locations/layout reconciliation.
- Group Patient Room function/capacity remains unresolved and distinct from Two-Patient Room.
- DEL MEDICAL FWFC footprint is provisional pending dimensioned drawing.
- `EXPL. RM` equipment-storage assignment with six furnishings is reported by current package; source abbreviation remains unknown.
- Geometry remains `abstract_feet`, not physical calibration.
- Interactive unrestricted build mode remains unimplemented.

## Files changed in this review

- `completed_v0_7/prototype.gd`: fixed baseline button signal; adjusted expected counts during reconciliation, but current total/per-floor expectations remain contradictory and are not accepted.
- `completed_v0_7/map_view.gd`: corrected footprint render variable scope after Godot diagnostics.
- `completed_v0_7/validate_prototype_data.py`: expected rehab and total count checks adjusted, but not executed; check values against actual inventory before accepting.
- `completed_v0_7/prototype_smoke_test.gd`: expected values were inspected but no successful smoke test was run; any changed expectation must be verified.
- Added this report.

## Test commands/results

- `python3 completed_v0_7/validate_prototype_data.py` → blocked, `python3: inaccessible or not found`.
- `git branch --show-current; git rev-parse HEAD; git status --short --branch; git log -1 --oneline` → blocked, `git: inaccessible or not found`.
- Godot scene smoke via `run_scene(res://completed_v0_7/prototype.tscn)` → failure: initial script parse error; repaired, then map-view parse errors; repaired, then stall at 46 frames. No clean successful final smoke result.
- All-floor visual review → not performed because no successful completed rendering.

## Recommendation

**Do not advance or call the base maps accepted.** First run the Python validator in a Python-capable environment and use its actual counts to reconcile 389 vs 391 rehab room records and the separate 45 corridor records. Update runtime/test expectations from that single authoritative count, then run Godot 4.8 import, smoke test, and visual inspection of all three floors. No commit can be reported because Git is unavailable; no changes were made to `main`.