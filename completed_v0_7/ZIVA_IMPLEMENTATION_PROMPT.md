# Ziva Implementation Assignment — Hospital Floor Generator v0.6

> **HOLD: do not start implementing the generator.** Parts of the randomization model still need correction (`GENERATOR_SPEC.md`, section 7). Wait for the corrected specification.

Once the hold is lifted, you are implementing the first bounded playable prototype for Zombie Hospital. Act as a senior game/engine engineer.

## Read first
`GENERATOR_SPEC.md` is authoritative for scope, data authority, grid scale, footprint schema, pipeline and acceptance criteria. Also read `README.md`, `CHANGE_REPORT_v0_6.md` (open data issues), and the JSON files. Use the contents of `zombie_hospital_floor_generator_package_v0_6.zip` as source data. This assignment does not restate the specification.

## Workflow
1. Inspect the repository, branch, working tree, structure, build system, tests and conventions. Do not assume an engine, language or architecture.
2. Report the current state and the smallest safe implementation path before changing anything.
3. Preserve existing work; do not overwrite or broadly refactor unrelated systems.
4. Create a feature branch if the repository supports it, and record the starting commit.
5. Implement in small, testable increments. Keep data separate from code, and do not hardcode probabilities.
6. Run automated tests and the actual application; fix regressions.
7. Make coherent, descriptive commits. Do not claim tests passed unless you ran them.
8. Finish with a concise report: files changed, architecture, run instructions, test results, commit hash, limitations, next step.

## Data rules
- Instantiate `room_furnishing_manifest.json` exactly. Do not invent room contents or apply generic profiles in its place.
- Do not rename object IDs, discard source files or regenerate component mappings. Component mappings are a taxonomy, not proof that a part is recoverable or interchangeable.
- Take footprints from `objects.json`; honor `floor_occupancy`, the mounted-object detach rule and `null` dimensions.
- Make the loader tolerant of later calibrated geometry, and state the calibration limitation in the UI or documentation.

## Parallel agents
Use them only for genuinely independent tasks with explicit file ownership. Do not have several agents edit the same files. Integrate through Git, review diffs and test after integration.

## Completion standard
A small, runnable, inspectable prototype: not a mockup, not design-only, and not a claim that the whole game is built. If the repository cannot support the full assignment safely, deliver the smallest end-to-end vertical slice and report what remains.
