# Zombie Hospital prototype

Open `res://completed_v0_7/prototype.tscn` or run it as the configured project main scene. Select a floor, enter an integer seed, choose **Show authored baseline** or **Generate seeded variant**, and use **Export JSON + report** to save under `user://prototype_exports/`.

The viewer displays abstract geometry room outlines and authored item anchor markers; source-image display is shown when Godot has imported the JPGs. Geometry is not calibrated; markers/preview additions do not claim collision-safe placement. Generation additions are isolated prototype-only per-object rolls based on catalogue home-room affinity, seed, and a 0.12 sampling rate, not approved canonical profile data. Conditions and relocation remain blocked and reported.