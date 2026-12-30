# Reusable Component System

The 130 catalogue objects now reference a shared component library. Each object retains its original part wording in `source_part_description`, while `component_id` points to a generalized, reusable material/assembly class. This is intentionally a middle level: broad enough for crafting interchangeability, specific enough to preserve meaningful material differences.

Example: a hospital bed frame, trolley frame and chair frame can all reference `structural_frame`; a spear recipe may accept a suitable `structural_frame` member or a long rigid `rigid_panel`/rod-like resource once dimensions and material suitability are checked. It should not accept every frame blindly.

Do not flatten away object-specific parts. The original description remains available for salvage identity, condition, and yield. Component classes are the crafting compatibility layer, not a claim that every instance is identical.

Each component class should later gain instance properties: material, length/width/thickness, mass, condition, rigidity, flexibility, conductivity, sharpness, purity, and quantity as appropriate. Recipes should declare required class plus constraints, rather than require one exact source object.
