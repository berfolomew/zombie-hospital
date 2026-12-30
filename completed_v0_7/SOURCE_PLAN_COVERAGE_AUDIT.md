**SUPERSEDED:** This audit is retained as historical source-plan comparison only. The source plans are no longer constraints on active game geometry. See `PROTOTYPE_COMPLETION_HANDOFF.md` for the active freeform connected layout and validation status.\n\n# Source-Plan Coverage Audit — v0.7

**Branch:** `repair-v0-7-foundation`  
**Historical status:** Source-plan comparison retained for provenance; not an active layout acceptance checklist.  
**Purpose:** Compare visible source-plan spaces with the current geometry annotations. This document is an evidence ledger, not an architectural certification.

## Method and limits

The three `*_source.webp` files were inspected directly. Existing geometry room names and coordinates were compared with visible labels and partitions. A visible label is considered represented only when an existing geometry room can reasonably be matched to it. Similar naming is not treated as proof of exact boundary alignment.

Do not add a guessed room type, furnishing eligibility, spawn weight, placement rule, condition distribution, or baseline item. Where a label is uncertain, retain it as an unresolved source observation until the source can be read more clearly.

## 1. Clinical and diagnostic floor

Current geometry: 39 room annotations, plus four separately annotated open-use waiting/play areas. The source image directly confirms 14 additional labelled spaces or distinct open-use areas, of which 13 have legible labels and one has an unclear room number that are not represented by current room annotations; several of the waiting areas may need to be modelled as shared circulation rather than enclosed rooms.

### Clearly visible source spaces not represented by a current room annotation

| Visible source label / space | Audit status | Notes |
|---|---|---|
| Administration Office 101 | Approximate geometry added | Visible adjacent to the south entrance/waiting area; room is unclassified and has no assigned baseline objects pending access review. |
| Waiting 110 | Open-use area annotated | Represented as a separate open-use/circulation zone, not an enclosed room; exact partitioning remains pending visual review. | Long waiting area adjoining the row of exam offices. |
| Waiting 111 | Open-use area annotated | Represented as a separate open-use/circulation zone, not an enclosed room; exact partitioning remains pending visual review. | Long central waiting/circulation area. |
| Children's Play Area 112 | Open-use area annotated | Represented as a separate open-use/circulation zone, not an enclosed room; exact partitioning remains pending visual review. | Explicitly labelled space adjoining Waiting 111. |
| Waiting 113 | Open-use area annotated | Represented as a separate open-use/circulation zone, not an enclosed room; exact partitioning remains pending visual review. | Waiting area at the far end of the same run. |
| Office 701 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Small room adjacent to Adult Emergency Room 702. |
| Ultrasound 603 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Separate labelled imaging room. |
| X-Ray 601 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Separate labelled imaging room. |
| Male Changing 303 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Adjacent to the operating-room suite. |
| Exam 302 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Distinct small exam room beside the operating-room suite. |
| Nurse Station 316 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Clearly labelled nurse station beside the operating-room suite. |
| Female Changing 301 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Adjacent to the operating-room suite. |
| Exam 304 | Approximate geometry added | Source label and enclosure added; no baseline objects assigned, and access/door positions remain pending visual review. | Small room adjacent to the operating-room suite. |
| Medical storage (number unclear) | Unresolved | Visible adjacent to imaging rooms; label is not sufficiently legible to assert an exact room identity. |

### Represented source spaces

The current geometry includes the six north-side wards, two operating rooms, three delivery/labor rooms, sterile storage, laboratory spaces, dental spaces, pharmacy, kitchen, laundry, CT scanner, imaging waiting, emergency rooms, main entrance, and five exam offices (105–109).

### Required next actions

1. Verify the approximate new room enclosures and open-use zones against a higher-resolution source, then correct boundaries and add only confirmed door openings.
2. Recheck the unclear labels against a higher-resolution source before naming or classifying them.
3. Revisit the large waiting/circulation areas: do not treat open waiting space as a room if the source indicates it is a shared corridor or open public area.
4. Reconcile the resulting room and door annotations with the TMJ map and source-image transform.

## 2. Outpatient clinic floor

Current geometry: 44 room annotations.

The visible source plan contains the major room groups currently represented in geometry: north-west and north-east doctor/exam rooms, nurse stations, reception, west-side doctor/exam rooms, treatment rooms, central records/breakroom/ultrasound/laboratory/treatment spaces, east-side offices/exam rooms and storage/housekeeping, and the south row of doctor/exam rooms.

This is a stronger apparent match than the clinical/diagnostic floor, but it is not accepted yet. The next review must verify each partition and door position against the source, especially:
- The reception and north public entrance/corridor.
- The west and east side corridors and their connections to the central room groups.
- The stepped nurse-station and treatment-room boundaries.
- The south row and the continuous public circulation space immediately north of it.

Do not infer a room merely from furniture symbols in an open circulation area.

## 3. Inpatient rehabilitation floor

Current geometry: 29 room annotations (including the newly traced “EXPL. RM” enclosure).

The visible source plan appears to contain the patient rooms and support spaces currently represented, including the north patient-room row, west patient rooms, toilet/shower/mechanical rooms, quiet room, medical storage/records, offices, counselling, intake, east-side washrooms, study/library, group patient room, activity room, and storage.

### Clearly visible source space not represented by a current room annotation

| Visible source label / space | Audit status | Notes |
|---|---|---|
| “EXPL. RM” | Geometry added; access unresolved | A distinct enclosure is labelled near the central/east staff-support area. Its footprint is now annotated approximately and retains the exact abbreviation. Room type and furnishing profile remain unclassified; no baseline items were added. The source doorway is not sufficiently clear to assert a door/connection, so access is intentionally left unresolved. |

The large central open area is not automatically a missing room; it may be common circulation or shared patient/staff space. It must be traced as circulation/open area where appropriate, not filled with invented room rectangles.

## 4. Data-integrity reconciliation completed on the repair branch

The Tiled room-annotation layers have been rebuilt from the canonical geometry records for all three floors. This resolves prior annotation drift:

- Clinical/diagnostic: 39 geometry rooms and 39 synchronized Tiled room annotations; nine labelled room spaces have been added with unclassified/pending-access status.
- Outpatient: 44 geometry rooms and 44 synchronized Tiled room annotations; 8 missing annotations were restored.
- Inpatient rehabilitation: 29 geometry rooms and 29 synchronized Tiled room annotations; the stale extra “Two-Patient Room NE2” annotation was removed, and “EXPL. RM” was added as an unclassified enclosure.
- Tiled room IDs now use canonical geometry IDs rather than independent sequential labels.
- Tiled room rectangles are derived from geometry coordinates at 16 pixels per abstract map unit.
- `floor_templates.json` room IDs now match geometry IDs, and its room rectangles were checked against the same transform.
- The static validator now enforces Tiled-to-geometry and floor-template-to-geometry room ID, name, and rectangle synchronization.

These changes repair data consistency, not source-plan completeness. The rehabilitation “EXPL. RM” enclosure and nine clinical room labels now have approximate geometry records; their access/door details remain open. Four clinical waiting/play labels are represented as open-use zones. Outpatient circulation/partition review also remains open. No baseline furnishing instances were changed by this reconciliation.

## 5. Acceptance gates

The floor-plan work is not ready for owner acceptance until:

- Every clearly labelled enclosed source room has a matching geometry annotation or a documented reason for exclusion.
- Room boundaries follow the source partitions without unintended overlap or drift.
- Open circulation areas are represented separately from enclosed rooms.
- Door markers correspond to visible wall openings and connect the correct spaces.
- Corridor routes are continuous where the source plan shows continuous circulation.
- The source image, geometry, and TMJ rendering remain aligned.
- Static validation and Godot 4.8 smoke tests pass after the final geometry changes.

The existing validator's pass means the checked data is internally consistent. It does not establish source-plan completeness or architectural correctness.


### Follow-up geometry change

The “EXPL. RM” enclosure has been added to rehabilitation geometry, the floor template, Tiled annotation layer, and manifest as an unclassified, non-populating room. Its approximate footprint follows the visible enclosure; no doorway or room connection was invented. The validator's expected room count was updated to 29 for this floor (103 total). This is a source-coverage improvement, not full floor acceptance.


### Clinical coverage pass

Nine additional labelled clinical spaces were added as unclassified room records: Administration Office 101, Office 701, Ultrasound 603, X-Ray 601, Exam 304, Male Changing 303, Nurse Station 316, Female Changing 301, and Exam 302. Four waiting/play labels were added as open-use zones rather than enclosed rooms. All additions have no baseline furnishings and are marked pending visual boundary/door review. This raises the room total to 112 (39 clinical, 44 outpatient, 29 rehabilitation). These approximate traces improve label coverage but do not close the visual acceptance gate.


## Superseded by freeform connected layout

The source-plan coverage audit is retained as historical provenance only. The active game geometry no longer treats the source plans as constraints. All three floors have been reorganized into room rows with dedicated corridor doors, two continuous circulation spines, and cross-corridors. The source-plan overlay is disabled by default in the prototype. The new geometry is a deliberate gameplay layout, not an architectural reconstruction.
