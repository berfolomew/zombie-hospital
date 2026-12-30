# First-person hospital GLB asset replacement

The first-person prototype can replace procedural prop placeholders with a reusable library of cached, textured GLB models. The current multi-family pass uses 30 CC0 model families. The troublesome Stainless Instrument Trolley download is deliberately excluded.

## Model library and licenses

The model pages below identify the downloads as CC0 1.0, allowing modification and commercial use without attribution.

| Runtime family | Model | Source page |
|---|---|---|
| Bed | Adjustable Hospital Bed | https://mint.gg/free-3d-models/adjustable-hospital-bed |
| Gurney / stretcher | Hospital Gurney Stretcher | https://mint.gg/free-3d-models/hospital-gurney-stretcher |
| Wheelchair | Folding Wheelchair | https://mint.gg/free-3d-models/folding-wheelchair |
| Cabinets / lockers / shelving | Hospital Bedside Cabinet | https://mint.gg/free-3d-models/hospital-bedside-cabinet |
| Patient monitors / display props | Hospital Patient Monitor | https://mint.gg/free-3d-models/hospital-patient-monitor |
| Carts / trolleys | Medical Crash Cart | https://mint.gg/free-3d-models/medical-crash-cart |
| Seating | Hospital Waiting Room Chairs | https://mint.gg/free-3d-models/hospital-waiting-room-chairs |
| Exam / treatment tables | Hospital Exam Table | https://mint.gg/free-3d-models/hospital-exam-table |
| Mobile privacy screens | Hospital Privacy Screen | https://mint.gg/free-3d-models/hospital-privacy-screen |
| Waste / sharps containers | Biohazard Waste Bag Bin | https://mint.gg/free-3d-models/biohazard-waste-bag-bin |
| CT / MRI scanner family | CT Scanner Machine | https://mint.gg/free-3d-models/ct-scanner-machine |
| ECG carts | ECG Machine | https://mint.gg/free-3d-models/ecg-machine |
| Ultrasound | Ultrasound Machine | https://mint.gg/free-3d-models/ultrasound-machine |
| Mammography | Mammography Machine | https://mint.gg/free-3d-models/mammography-machine |
| Anesthesia | Anesthesia Machine | https://mint.gg/free-3d-models/anesthesia-machine |
| Oxygen cylinder assembly | Medical Oxygen Cylinder | https://mint.gg/free-3d-models/medical-oxygen-cylinder |
| Fire extinguisher | Fire Extinguisher | https://mint.gg/free-3d-models/fire-extinguisher |
| Tables / desks / counters | Oak Dining Table | https://mint.gg/free-3d-models/oak-dining-table |
| Bookshelves / literature racks | Wooden Bookshelf | https://mint.gg/free-3d-models/wooden-bookshelf |
| Sink / washbasin family | Pedestal Bathroom Sink | https://mint.gg/free-3d-models/pedestal-bathroom-sink |
| Toilets | White Porcelain Toilet | https://mint.gg/free-3d-models/white-porcelain-toilet |
| Refrigerators | Refrigerator | https://mint.gg/free-3d-models/white-top-freezer-refrigerator |

| Surgical / dental operating lights | Surgical Operating Light | https://mint.gg/free-3d-models/surgical-operating-light |
| Hand-hygiene dispenser | Hand Sanitizer Dispenser Stand | https://mint.gg/free-3d-models/hand-sanitizer-dispenser-stand |
| Commercial laundry washer | Front Load Washing Machine | https://mint.gg/free-3d-models/front-load-washing-machine |
| Commercial laundry dryer | Clothes Dryer | https://mint.gg/free-3d-models/clothes-dryer |
| Dishwasher | Built-In Dishwasher | https://mint.gg/free-3d-models/built-in-dishwasher |
| Commercial oven | Built-In Wall Oven | https://mint.gg/free-3d-models/built-in-wall-oven |
| Commercial range | Gas Stove | https://mint.gg/free-3d-models/kitchen-gas-stove |
| Whiteboards | Wall Mounted Whiteboard | https://mint.gg/free-3d-models/wall-mounted-whiteboard |

License reference: https://creativecommons.org/publicdomain/zero/1.0/

## Runtime behavior

- The authored map geometry, furnishing manifests, object inventory, and procedural fallback models are not changed.
- The loader starts only after the procedural hospital, player, and interface have been built.
- Only model families that have matching targets on the currently selected floor are requested.
- Requests run sequentially, on a threaded HTTPRequest, with a 60-second timeout and a 12 MB response limit.
- Every response is checked for successful HTTP status and the GLB file signature before it is cached.
- Imported models are duplicated into every matching target on the active floor. Replacement is batched with frame yields.
- Each model family has its own local cache file under `user://zombie_hospital_assets/`; later launches and floor switches reuse cached files.
- If a download or import fails, that family's procedural props remain visible and the loader continues to other families.
- The prototype switches one floor into the scene at a time. Each floor independently replaces all matching targets when it is selected.

## Coverage and deliberate limits

The current mapping covers 68 of the 92 distinct object IDs used by the authored furnishing manifests, representing 720 of 967 placed instances (74.5%). The remaining 24 specialized object IDs retain their procedural placeholders because no sufficiently appropriate replacement has been selected in this pass. This is intentional: a visibly unrelated model should not be substituted merely to force every catalogue entry to use a GLB.

The loader does not download the former Stainless Instrument Trolley model. Instrument trolley and other cart-like targets use the separate Medical Crash Cart model family instead. No trolley GLB is requested.

These models are static set-dressing props. This pass does not add animation, furnishing collision, or changes to authored placement. The models are not committed into the repository: the first time a particular family is needed on a device, it requires an internet connection; after caching, that family is available offline on that device.
