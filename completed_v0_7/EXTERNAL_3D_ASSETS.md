# First-person hospital GLB asset pack

The first-person prototype can replace its procedural placeholders with six reusable, textured GLB props. The files are downloaded on first use and cached locally under `user://zombie_hospital_assets/`; subsequent runs use the cached files.

## Assets and licenses

All six source model pages identify their downloadable GLB and embedded textures as CC0 1.0. The assets may be modified and used in commercial projects without attribution.

| In-game category | Asset | Source | Published mesh detail |
|---|---|---|---:|
| Hospital beds | Adjustable Hospital Bed | https://mint.gg/free-3d-models/adjustable-hospital-bed | 19,814 triangles |
| Wheelchairs | Folding Wheelchair | https://mint.gg/free-3d-models/folding-wheelchair | 19,400 triangles |
| Bedside cabinets | Hospital Bedside Cabinet | https://mint.gg/free-3d-models/hospital-bedside-cabinet | 19,064 triangles |
| Patient monitors | Hospital Patient Monitor | https://mint.gg/free-3d-models/hospital-patient-monitor | 19,174 triangles |
| Medical crash carts | Medical Crash Cart | https://mint.gg/free-3d-models/medical-crash-cart | 19,942 triangles |
| Instrument trolleys | Stainless Instrument Trolley | https://mint.gg/free-3d-models/stainless-instrument-trolley | 18,790 triangles |

License reference: https://creativecommons.org/publicdomain/zero/1.0/

## Runtime behavior

- The prototype keeps its existing procedural furnishing as a fallback.
- On first use, it requests the GLB from the source download endpoint, checks the response is a GLB, and writes it to the user's local cache.
- Godot's runtime glTF importer loads the cached file and replaces up to eight matching placeholders per asset category on the active floor.
- The imported model is uniformly scaled to a category-specific display envelope and centered on the floor.
- If the network request or import fails, the original placeholder remains visible and an error is logged. No authored map data or furnishing manifest is changed.

## Important limitation

The GLB files are not committed into the repository in this implementation. A first launch on each device needs an internet connection to obtain the assets; after successful caching, the models are available offline on that device. The source download URLs are third-party dependencies and may change. If the project later adopts a packaged offline asset bundle, these same CC0 GLBs can be downloaded once and moved into the project's asset directory without changing the source licenses.

The models are static set-dressing props. They do not include animation or furnishing collision in this pass.
