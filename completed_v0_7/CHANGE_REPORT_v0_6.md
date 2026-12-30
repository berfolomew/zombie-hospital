# Change report: v0.5 to v0.6

Removed the 16 objects with undefined dimensions from the catalogue, randomizer profiles, baseline profiles and room furnishings. Their IDs are listed in `retired_object_ids`.

- Catalogue: 146 → 130 objects, all with provisional dimensions.
- Furnishing instances: 787 → 757.

| Removed object | Instances removed |
|---|---|
| Display screen / presentation monitor | 1 |
| Procedure light | 3 |
| X-ray imaging system | 0 |
| Imaging control console | 0 |
| Lead protective apron | 0 |
| Imaging positioning aids | 0 |
| Patient monitor | 10 |
| Fetal monitor | 3 |
| Laboratory analyzer | 3 |
| Laboratory eyewash station | 0 |
| Cleaning equipment set | 0 |
| Air-handling unit | 2 |
| Electrical transformer | 2 |
| Water pump assembly | 2 |
| Plumbing / medical-gas manifold | 2 |
| Building-services control panel | 2 |

## Effects to review
- Mechanical rooms now hold only two ventilation fans and an electrical panel, all mounted, so they start with no floor objects.
- The X-ray room profile now holds only a storage cabinet (no current room uses it). There is no X-ray machine in the catalogue.
- Delivery rooms, operating rooms, emergency rooms and CT rooms have no patient monitor.

## Still open
Randomization probabilities other than the mounted and architectural rules are inherited and not finalized; implementation stays on hold. Rooms are not calibrated, so grid containment and collisions are unchecked.
