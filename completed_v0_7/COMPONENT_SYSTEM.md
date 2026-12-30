# Component taxonomy — v0.7

`component_library.json` defines generalized reusable component classes. Each catalogue object's original `component_parts` descriptions are identity-bearing source data and must be preserved verbatim. `component_ids` link those parts to generalized classes; a class assignment is not proof of recoverability, interchangeability, or salvageability.

Authority: object-specific source wording and mapping are in `objects.json`; generalized class IDs/names/descriptions are in `component_library.json`. Every referenced ID must resolve, but generalized classes must never replace source part labels. Changes to taxonomy require traceable mapping review. This package preserves the v0.6 component system content and supplements this rule.