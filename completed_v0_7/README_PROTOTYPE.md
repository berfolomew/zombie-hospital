# Zombie Hospital prototype

Open `res://completed_v0_7/prototype.tscn` or run it as the configured project main scene. Select a floor, enter an integer seed, choose **Show authored baseline** or **Generate seeded variant**, and use **Export JSON + report** to save under `user://prototype_exports/`.

The viewer displays abstract geometry room outlines and authored item anchor markers. Source-image display depends on successful Godot image loading/import. Geometry is not calibrated; markers are authored normalized anchors, not physical footprints or collision guarantees.

**Procedural population is currently blocked intentionally.** The canonical object profiles still contain owner-decision-required nulls for eligibility, population weights, placement zones and condition distributions. The prototype accepts a seed and exports a clearly labelled blocked-baseline result, but it does not invent additions or reinterpret catalogue `home_room` affinity as room eligibility. The authored baseline remains unchanged.

The map preview distinguishes prototype-only markers if any are ever supplied by a future supported generation stage. No condition or relocation simulation is currently claimed.
