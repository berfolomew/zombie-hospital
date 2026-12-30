# v0.7 Independent Audit — TMJ and Asset Paths — Pass 02

**Date:** 2026-12-29  
**Branch:** `repair-v0-7-foundation`  
**Scope:** Tiled JSON map structure, map image paths, floor-template/index asset paths, annotation bounds, and checked import metadata.  
**Status:** Repository-level checks passed after targeted corrections; Godot/Tiled application loading remains unverified.

## 1. Corrections made

### A. Fixed all three Tiled source-image paths

Each TMJ image layer previously referenced a non-existent relative location under `../References/`. The source JPEGs are actually stored beside the TMJ files inside `completed_v0_7/`.

Updated all three references to the matching local filenames:

- `map_001_clinical_diagnostic_floor_source.jpg`
- `map_002_outpatient_clinic_floor_source.jpg`
- `map_003_inpatient_rehabilitation_floor_source.jpg`

All three referenced JPEG files are tracked in the package.

### B. Fixed floor-template and template-index paths

The v0.7 JSON files previously referred to `MapTemplates/` and `References/` paths that do not exist in the repository layout. Updated both `floor_templates.json` and `template_index.json` to use the actual project-root-relative paths under `completed_v0_7/`.

All six TMJ/source-image path references now resolve to tracked package files.

### C. Corrected the rehabilitation Tiled map width

The rehabilitation map's room annotations extended to x = 1792 pixels, but the map width was only 96 tiles × 16 pixels = 1536 pixels. Its geometry file reaches 112 abstract design units, and the Tiled annotation coordinates are consistent with that 112-unit width at 16 pixels per unit.

Expanded the rehabilitation TMJ width from **96 to 112 tiles**, and updated the matching `floor_templates.json` width from **96 to 112**. This places all 29 room annotations inside the map bounds. It does not change the source JPEG dimensions or claim that the source drawing itself has been resized.

## 2. Post-correction verification

| Check | Clinical/Diagnostic | Outpatient | Rehabilitation |
|---|---:|---:|---:|
| Map dimensions (tiles) | 96 × 79 | 96 × 63 | 112 × 56 |
| Room annotation objects | 30 | 36 | 29 |
| Duplicate object IDs | 0 | 0 | 0 |
| Out-of-bounds annotation objects | 0 | 0 | 0 |
| Missing source-image path | 0 | 0 | 0 |
| Non-finite/invalid annotation coordinates | 0 | 0 | 0 |

All three maps retain unique layer IDs and valid tile-layer array lengths from the previous inspection. The floor-template and template-index paths now resolve to the actual tracked files.

## 3. Tiled map status and limitations

Each TMJ contains:

- A source-floorplan image layer.
- A tile layer named **"Generated floor grid (to be traced)"**.
- An approximate room-annotation object layer.

Each tile layer currently contains only zero-valued cells, and each map has zero tileset entries. This is consistent with an explicitly untraced/unfinished floor-grid layer; it is not a completed walkable or architectural tile map. No tileset was invented or added.

The rehabilitation map width correction fixes the mismatch between its geometry/annotation extent and its map boundary. Visual alignment of the room annotations to the source image still requires opening the maps in Tiled or Godot and inspecting them.

## 4. Godot import metadata

All six checked `.import` files point their `source_file` field to source assets that exist in the repository.

However, the three JPEG `.import` files contain `valid=false` and do not declare generated destination files. The SVG import metadata does declare generated cache paths under `.godot/imported/`, which are editor-generated cache paths and are not expected to be committed as source assets.

**Interpretation:** source JPEGs are present and their path strings resolve, but successful Godot import has not been established. A Godot 4.8 editor/headless reimport check is still required. Do not treat these metadata files alone as proof that the JPEG textures load successfully.

## 5. Remaining checks

1. Run Godot 4.8 headless import/reimport and capture actual output.
2. Open all three TMJ maps in Tiled/Godot and visually verify source-image alignment, annotation scale, and the rehabilitation map's expanded right-side extent.
3. Confirm the intended behavior of JPEG `.import` metadata and regenerate it through Godot if required.
4. Continue checking all project-wide resource references, not only the six image import files and the floor-template/index fields covered here.
5. Validate floor geometry against the actual source images and owner-approved scale assumptions.

## 6. Acceptance

**Pass 02: repository path and annotation-bound checks passed after the listed corrections.**

This does not constitute full v0.7 acceptance. Godot runtime/import behavior and visual correctness remain unverified. No merge to `main` is authorized by this report.
