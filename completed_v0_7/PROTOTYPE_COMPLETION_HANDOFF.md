# Prototype Handoff — Source-Faithful Hospital Map

**Target branch:** `repair-v0-7-foundation`  
**Scope:** Godot 4.8 hospital map and furnishing inspection/export prototype.  
**Main branch:** untouched; no merge or rebase has been performed.

## Current map totals

| Floor | Rooms | Furnishing instances |
|---|---:|---:|
| Clinical and diagnostic | 37 | 214 |
| Outpatient clinic | 44 | 274 |
| Inpatient rehabilitation | 29 | 299 |
| **Total** | **110** | **787** |

## Geometry revisions

- **Inpatient rehabilitation:** perimeter bounds trimmed to the outside walls of the room blocks; the redundant outer hallway ring is removed. Rooms open directly to the internal circulation areas where possible; only the small set of rooms without direct hallway access retains inter-room connections.
- **Outpatient clinic:** top, bottom, and right perimeter edges trimmed to meet the room backs. The left-side circulation strip remains. Six rooms use room-to-room access links; the rest open to the hallway/circulation floor.
- **Clinical and diagnostic:** removed the isolated bottom-row Main Entrance and Office 701. The perimeter bottom edge now meets the remaining bottom room row. Hallway access is direct wherever possible; only rooms without direct circulation access retain room-to-room links.
- **Outpatient furnishings:** filled the ten previously empty south-row rooms by reusing existing office and exam-room baseline layouts. No new object catalogue types or generation rules were invented.

## Validation scope

All retained rooms have door records and corresponding wall openings. Room-to-room connection metadata is symmetric. The geometry still uses uncalibrated `abstract_feet`; these checks do not certify collision-safe pathfinding, physical accessibility, or real-world dimensions.

Procedural generation remains intentionally blocked pending owner-approved per-object rules. The authored baseline outside the requested removed rooms is preserved.

## Git scope

Changes remain on `repair-v0-7-foundation`. `main` is untouched. Do not merge or rebase without explicit owner approval.
