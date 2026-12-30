# Selected Equipment Models and Measured Dimensions

## Purpose and measurement convention

The nine dedicated catalogue objects added for Dental Clinic 201, Laundry 501, and X-Ray 601 now have named representative models. Dimensions below are manufacturer-published dimensions or dimensions from the cited product documentation. Values are kept in inches. Where the manufacturer does not publish a complete floor plan envelope, the record says so and the tactical footprint remains provisional.

The current tactical grid is 24 in (2 ft) per square. For objects with a complete horizontal floor envelope, the catalogue grid footprint is rounded **up independently on each axis**. The model dimensions do not calibrate the current map geometry: the maps still use uncalibrated `abstract_feet`, and the viewer's room-normalized display footprints are not physical collision certification.

## Dental Clinic 201

| Catalogue object | Selected model | Published dimensions / envelope | Tactical footprint |
|---|---|---|---|
| Dental treatment chair | Belmont EVOGUE Q3300 | 78.375 in overall length × 24.25 in chair width; seat height 15.75–31.5 in. Manufacturer drawing tolerance ±10%. | 2 × 4 squares |
| Dental operating light | Belmont Clesta LED, unit-mount AL-301R | Articulated arm segments 28.25 in and 29 in; light pattern 6.125 × 3.125 in; focal distance 25.625 in. | 1 × 1 detached mounting-anchor square; arm reach is not a static floor footprint |
| Dental instrument delivery unit | Belmont EVOGUE Flex Cart Delivery System | 18 × 18 in plan footprint; 27 in height. Drawing tolerance ±10%. | 1 × 1 square |

The chair, light, and delivery unit are selected from the Belmont equipment family. The light is treated as a unit-mounted articulated fixture, not a floor-standing lamp. The delivery unit is specifically the cart configuration, not the larger swing-mounted room installation.

Sources:
- Q3300 chair: https://dental.takarabelmont.com/dental-chairs/q3300-dental-chair/
- Q3300 dimensional drawing: https://dental.takarabelmont.com/wp-content/uploads/2026/02/QUOLIS-Product-Brochure.pdf
- Clesta LED: https://belmontequip.com/dental-lights/clesta-led-dental-light/
- Clesta AL-301R dimensional drawing: https://s3images.coroflot.com/user_files/individual_files/499132_MtWjGevHKdSxziGpbsnbZzIfY.pdf
- EVOGUE Flex: https://dental.takarabelmont.com/dental-delivery-systems/evogue-flex-delivery-system/
- EVOGUE Flex installation manual: https://dental.takarabelmont.com/wp-content/uploads/2026/02/Evogue-Flex-Instruction-Manual.pdf

## Laundry 501

| Catalogue object | Selected model | Published dimensions | Tactical footprint |
|---|---|---|---|
| Commercial laundry washer | Electrolux Professional W555H washer-extractor | 23.4375 W × 26.8125 D × 32.75 H in (595 × 681 × 832 mm) | 1 × 2 squares |
| Commercial laundry dryer | Electrolux Professional DE-635 single-pocket dryer | 28.125 W × 47.625 D × 66.625 H in (715 × 1210 × 1690 mm) | 2 × 2 squares |
| Linen sorting table | Winholt DTR-3072-HKD stainless-steel work table | 72 W × 30 D × 33.5 H in | 3 × 2 squares |

The dryer selection is the **single-pocket DE-635**, not the larger stacked DE-635S. The table is a commercial stainless-steel work table selected as the representative sorting/folding surface; it is not claimed to be a healthcare-only product.

Sources:
- W555H product: https://electroluxprofessional.maran-pro.com/en/electrolux/laundry/front-load-washers/washer-fl-w555h-and-qwc-compass-pro/w555h/
- Electrolux Professional laundry range dimensions: https://www.electroluxprofessional.com/gb/wp-content/uploads/2017/06/Hospitality-Laundry-Range-Overview-2017.pdf
- DE-635 specification sheet: https://albertalaundry.com/wp-content/uploads/2021/07/Electrolux_Professional-Line6000-Spec_Sheet-Coin-Dryer.pdf
- Winholt DTR-3072-HKD: https://www.culinarydepotinc.com/winholt-dtr-3072-hkd-72-w-x-30-d-x-33-5-h-16-gauge-stainless-steel-work-table/

## X-Ray 601

| Catalogue object | Selected model | Published dimensions / envelope | Tactical footprint |
|---|---|---|---|
| General radiography X-ray system | DEL MEDICAL FWFC floor-to-wall / floor-to-ceiling tube-stand system | Standard rail length 8 ft; 72 in longitudinal travel on standard rail; 12–73 in vertical travel; 9 in transverse travel; 200 lb system weight. Manufacturer product page does not provide the complete rail/base plan dimensions. | 4 × 2 provisional squares; base/rail plan drawing still required |
| Radiographic patient table | DEL MEDICAL RT100 four-way floating table | Tabletop 86.66 × 32 in; base 43 × 29 in; height 33.5 in; 700 lb patient capacity. | 4 × 2 squares using the full tabletop envelope |
| Radiographic wall detector stand | DEL MEDICAL VS100 wall stand | 85.1 in column height; 23.3 in receptor width; 10.85 in wall-to-receptor depth; 58.4 in receptor travel. | 1 × 1 detached floor-state square; no separate floor occupancy while mounted |

The FWFC system is the only one of these three where the manufacturer product page does not provide a complete floor-plan envelope. Its selected model and operating dimensions are recorded, but its 4 × 2 tactical footprint remains explicitly provisional. The RT100 footprint uses the tabletop envelope rather than only the smaller pedestal base, so the tactical object represents the full horizontal equipment envelope.

Sources:
- DEL MEDICAL FWFC: https://delmedical.com/p/fwfc/
- DEL MEDICAL RT100: https://delmedical.com/p/rt100/
- DEL MEDICAL VS100: https://delmedical.com/p/vs100/

## Implementation notes

- Model selection and physical measurement are now recorded in `objects.json` under each object's model-reference fields.
- `grid_width` and `grid_depth` use 24 in tactical squares and are rounded up per axis.
- The model measurements do not alter map geometry or claim that a particular room physically accommodates the equipment.
- The X-ray room geometry and other map dimensions remain uncalibrated. Before asserting real-world room fit, calibrate the map and compare full manufacturer installation clearances, not only equipment cabinet dimensions.
- A model reference is a representative source for the catalogue object's dimensions and appearance; it does not make the game's object a purchasable or exact digital twin.
