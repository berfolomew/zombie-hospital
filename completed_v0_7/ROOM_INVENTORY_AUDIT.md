# Room Inventory and Layout Audit

## Scope

This audit covers every room in the three fixed authored maps. It does not generate rooms, furnish rooms procedurally, or change any authored room inventory. Repeated layouts are reused only where the room function and exact object arrangement match.

## Results

- Total rooms: 110.
- Furnished rooms: 110.
- Empty rooms: 0.
- Room furnishing instances: 922.
- Exact repeated-layout groups: 18, covering 78 rooms.
- Furnished rooms with individually authored/singleton layouts: 32.

## Individually authored or singleton rooms

| Floor | Room | Profile | Objects |
|---|---|---|---:|
| Clinical and Diagnostic Floor | Sterile Storage 307 | clean_utility | 4 |
| Clinical and Diagnostic Floor | Dental Clinic 201 | dental_clinic | 6 |
| Clinical and Diagnostic Floor | Dental Exam 200 | exam_room | 8 |
| Clinical and Diagnostic Floor | Pharmacy 400 | pharmacy | 7 |
| Clinical and Diagnostic Floor | Kitchen 500 | kitchen | 10 |
| Clinical and Diagnostic Floor | Laundry 501 | laundry | 6 |
| Clinical and Diagnostic Floor | CT Scanner 604 | ct_room | 2 |
| Clinical and Diagnostic Floor | Imaging Waiting 606 | waiting_area | 8 |
| Clinical and Diagnostic Floor | Administration Office 101 | office | 5 |
| Clinical and Diagnostic Floor | Ultrasound 603 | ultrasound_room | 6 |
| Clinical and Diagnostic Floor | X-Ray 601 | xray_room | 5 |
| Clinical and Diagnostic Floor | Nurse Station 316 | nurse_station | 5 |
| Outpatient Clinic Floor | Reception | reception | 6 |
| Outpatient Clinic Floor | Breakroom | breakroom | 7 |
| Outpatient Clinic Floor | Records | records | 6 |
| Outpatient Clinic Floor | Laboratory | laboratory | 5 |
| Outpatient Clinic Floor | Counseling | office | 4 |
| Outpatient Clinic Floor | Office East 1 | office | 4 |
| Outpatient Clinic Floor | Office East 2 | office | 4 |
| Outpatient Clinic Floor | Storage and Housekeeping | storage | 6 |
| Inpatient Rehabilitation Floor | Two-Patient Room NE1 | patient_room | 15 |
| Inpatient Rehabilitation Floor | Quiet Room | quiet_room | 7 |
| Inpatient Rehabilitation Floor | Medical Storage / Records | records | 6 |
| Inpatient Rehabilitation Floor | Office 1 | office | 4 |
| Inpatient Rehabilitation Floor | Office 2 | office | 4 |
| Inpatient Rehabilitation Floor | Counseling | office | 4 |
| Inpatient Rehabilitation Floor | Intake | reception | 6 |
| Inpatient Rehabilitation Floor | Study / Library | study_library | 11 |
| Inpatient Rehabilitation Floor | Group Patient Room | patient_room | 15 |
| Inpatient Rehabilitation Floor | Activity Room | activity_room | 12 |
| Inpatient Rehabilitation Floor | Storage East | storage | 6 |
| Inpatient Rehabilitation Floor | EXPL. RM | equipment_storage | 6 |

## Formerly unresolved room

`EXPL. RM` is now assigned a distinct `equipment_storage` profile with six catalogue-backed instances: two open storage shelving units, two closed storage cabinets, and two medical supply carts. The source abbreviation itself remains unresolved; the equipment-storage function is an owner-approved practical assignment, not a claim about the original label.

## Explicitly preserved distinctions

- Group Patient Room is not treated as a copy of Two-Patient Room. Its intended capacity/function remains unconfirmed.
- Counseling rooms are not automatically treated as ordinary offices, even where their current object lists happen to match.
- Similar room labels do not override differences in intended use or object inventory.
- The remaining singleton rooms retain their existing individually authored inventories.

## Validation checks

- Every room furnishing instance references a catalogue object.
- All 922 instance IDs are unique.
- No normalized furnishing footprint extends beyond its room-local normalized bounds.
- No exact duplicate object/anchor/rotation records were found within a room.
- This is a static data audit; it does not certify real-world physical fit, collision safety, pathfinding, or runtime acceptance.

See `room_furnishing_manifest.json` for authoritative room inventories and `ROOM_LAYOUT_REUSE_INDEX.json` for exact repeated-layout groups.
