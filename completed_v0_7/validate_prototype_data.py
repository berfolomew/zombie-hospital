#!/usr/bin/env python3
"""Static integrity validator for the Zombie Hospital v0.7 prototype data.

This checks authored data consistency only. It does not certify visual alignment,
physical dimensions, collision safety, or Godot runtime behavior.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Any

TEMPLATES = {
    "map_001_clinical_diagnostic_floor": (30, 221, "map_001_clinical_diagnostic_floor_geometry.json", "map_001_clinical_diagnostic_floor.tmj"),
    "map_002_outpatient_clinic_floor": (36, 222, "map_002_outpatient_clinic_floor_geometry.json", "map_002_outpatient_clinic_floor.tmj"),
    "map_003_inpatient_rehabilitation_floor": (29, 314, "map_003_inpatient_rehabilitation_floor_geometry.json", "map_003_inpatient_rehabilitation_floor.tmj"),
}


class Validator:
    def __init__(self, package_dir: Path) -> None:
        self.package_dir = package_dir
        self.errors: list[str] = []
        self.summary: dict[str, Any] = {}

    def fail(self, message: str) -> None:
        self.errors.append(message)

    def load_json(self, filename: str) -> dict[str, Any]:
        path = self.package_dir / filename
        try:
            value = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            self.fail(f"{filename}: cannot read valid JSON ({exc})")
            return {}
        if not isinstance(value, dict):
            self.fail(f"{filename}: root must be a JSON object")
            return {}
        return value

    @staticmethod
    def finite_number(value: Any) -> bool:
        return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)

    def run(self) -> bool:
        objects_doc = self.load_json("objects.json")
        components_doc = self.load_json("component_library.json")
        profiles_doc = self.load_json("object_generation_profiles.json")
        manifest_doc = self.load_json("room_furnishing_manifest.json")
        floor_templates_doc = self.load_json("floor_templates.json")

        objects = objects_doc.get("objects", [])
        components = components_doc.get("components", [])
        profiles = profiles_doc.get("profiles", [])
        templates = manifest_doc.get("templates", {})
        if not isinstance(objects, list) or not isinstance(components, list) or not isinstance(profiles, list) or not isinstance(templates, dict):
            self.fail("One or more required top-level collections have the wrong type")
            return False

        object_ids = [str(row.get("id", "")) for row in objects if isinstance(row, dict)]
        component_ids = [str(row.get("id", "")) for row in components if isinstance(row, dict)]
        profile_ids = [str(row.get("object_id", "")) for row in profiles if isinstance(row, dict)]
        self._unique_nonempty("catalogue object", object_ids)
        self._unique_nonempty("component", component_ids)
        self._unique_nonempty("generation profile", profile_ids)

        object_set, component_set, profile_set = set(object_ids), set(component_ids), set(profile_ids)
        if len(objects) != 130:
            self.fail(f"catalogue count is {len(objects)}, expected 130")
        if len(components) != 40:
            self.fail(f"component count is {len(components)}, expected 40")
        if len(profiles) != 130:
            self.fail(f"profile count is {len(profiles)}, expected 130")
        if object_set != profile_set:
            self.fail(f"profile/catalogue ID mismatch: missing={sorted(object_set-profile_set)}, extra={sorted(profile_set-object_set)}")

        for row in objects:
            if not isinstance(row, dict):
                self.fail("catalogue contains a non-object record")
                continue
            oid = str(row.get("id", ""))
            for cid in row.get("component_ids", []):
                if str(cid) not in component_set:
                    self.fail(f"{oid}: unresolved component_ids reference {cid}")
            for part in row.get("component_parts", []):
                if isinstance(part, dict) and str(part.get("component_id", "")) not in component_set:
                    self.fail(f"{oid}: unresolved component_parts reference {part.get('component_id')}")

        if set(templates) != set(TEMPLATES):
            self.fail(f"manifest template IDs differ: {sorted(set(templates)^set(TEMPLATES))}")
        floor_template_rows = floor_templates_doc.get("templates", [])
        floor_template_map = {
            str(row.get("id", "")): row
            for row in floor_template_rows
            if isinstance(row, dict)
        }
        if set(floor_template_map) != set(TEMPLATES):
            self.fail("floor_templates.json IDs do not match the three prototype templates")

        global_room_ids: set[str] = set()
        global_instance_ids: set[str] = set()
        total_rooms = total_instances = 0
        template_summary: dict[str, Any] = {}
        for template_id, (expected_rooms, expected_instances, geometry_name, tmj_name) in TEMPLATES.items():
            template = templates.get(template_id, {})
            rooms = template.get("rooms", []) if isinstance(template, dict) else []
            if not isinstance(rooms, list):
                self.fail(f"{template_id}: rooms must be an array")
                continue
            geometry = self.load_json(geometry_name)
            geometry_rooms = geometry.get("rooms", [])
            geometry_ids = [str(r.get("id", "")) for r in geometry_rooms if isinstance(r, dict)]
            self._unique_nonempty(f"{template_id} geometry room", geometry_ids)
            if geometry.get("units") != "abstract_feet":
                self.fail(f"{geometry_name}: expected abstract_feet units")
            for geometry_room in geometry_rooms:
                if not isinstance(geometry_room, dict):
                    self.fail(f"{geometry_name}: non-object room geometry record")
                    continue
                for dimension in ("x", "y", "width", "height"):
                    if not self.finite_number(geometry_room.get(dimension)):
                        self.fail(f"{geometry_name}: {geometry_room.get('id')} has invalid {dimension}")
                if self.finite_number(geometry_room.get("width")) and self.finite_number(geometry_room.get("height")):
                    if float(geometry_room["width"]) <= 0.0 or float(geometry_room["height"]) <= 0.0:
                        self.fail(f"{geometry_name}: {geometry_room.get('id')} has non-positive room dimensions")
            manifest_ids: list[str] = []
            instance_count = 0
            for room in rooms:
                if not isinstance(room, dict):
                    self.fail(f"{template_id}: non-object room record")
                    continue
                rid = str(room.get("room_id", ""))
                manifest_ids.append(rid)
                if rid in global_room_ids:
                    self.fail(f"duplicate manifest room ID across templates: {rid}")
                global_room_ids.add(rid)
                items = room.get("objects", [])
                if not isinstance(items, list):
                    self.fail(f"{rid}: objects must be an array")
                    continue
                if room.get("object_count") != len(items):
                    self.fail(f"{rid}: object_count does not match objects array")
                instance_count += len(items)
                for item in items:
                    if not isinstance(item, dict):
                        self.fail(f"{rid}: non-object furnishing record")
                        continue
                    iid = str(item.get("instance_id", ""))
                    if not iid or iid in global_instance_ids:
                        self.fail(f"empty or duplicate baseline instance ID: {iid}")
                    global_instance_ids.add(iid)
                    if str(item.get("object_id", "")) not in object_set:
                        self.fail(f"{iid}: unresolved catalogue object {item.get('object_id')}")
                    position = item.get("position")
                    if not isinstance(position, dict) or not self.finite_number(position.get("x")) or not self.finite_number(position.get("y")):
                        self.fail(f"{iid}: missing or non-numeric normalized anchor")
                    elif not (0.0 <= float(position["x"]) <= 1.0 and 0.0 <= float(position["y"]) <= 1.0):
                        self.fail(f"{iid}: normalized anchor outside [0, 1]")
                    if not self.finite_number(item.get("rotation_deg")):
                        self.fail(f"{iid}: missing or non-finite rotation_deg")
                    footprint = item.get("footprint_normalized")
                    if not isinstance(footprint, dict) or not self.finite_number(footprint.get("width")) or not self.finite_number(footprint.get("height")):
                        self.fail(f"{iid}: missing or non-numeric normalized footprint")
                    elif float(footprint["width"]) <= 0.0 or float(footprint["height"]) <= 0.0:
                        self.fail(f"{iid}: normalized footprint must be positive")
                    if not str(item.get("placement_class", "")):
                        self.fail(f"{iid}: placement_class is missing")
            if set(manifest_ids) != set(geometry_ids):
                self.fail(f"{template_id}: manifest/geometry room IDs differ: missing geometry={sorted(set(manifest_ids)-set(geometry_ids))}, extra geometry={sorted(set(geometry_ids)-set(manifest_ids))}")
            if len(rooms) != expected_rooms:
                self.fail(f"{template_id}: room count {len(rooms)} != {expected_rooms}")
            if instance_count != expected_instances:
                self.fail(f"{template_id}: baseline instance count {instance_count} != {expected_instances}")
            total_rooms += len(rooms)
            total_instances += instance_count
            template_summary[template_id] = {"rooms": len(rooms), "baseline_instances": instance_count}

            tmj = self.load_json(tmj_name)
            width, height = tmj.get("width"), tmj.get("height")
            floor_row = floor_template_map.get(template_id, {})
            if floor_row:
                if floor_row.get("width_tiles") != width or floor_row.get("height_tiles") != height:
                    self.fail(f"{template_id}: floor_templates dimensions disagree with {tmj_name}")
                if floor_row.get("tile_pixels") != tmj.get("tilewidth") or tmj.get("tilewidth") != tmj.get("tileheight"):
                    self.fail(f"{template_id}: floor_templates tile pixel size disagrees with {tmj_name}")
            if not isinstance(width, int) or not isinstance(height, int):
                self.fail(f"{tmj_name}: map width/height must be integers")
            else:
                for layer in tmj.get("layers", []):
                    if isinstance(layer, dict) and layer.get("type") == "tilelayer":
                        if layer.get("width") != width or layer.get("height") != height:
                            self.fail(f"{tmj_name}: tile layer {layer.get('name')} dimensions do not match map")
                    if isinstance(layer, dict) and layer.get("type") == "imagelayer":
                        image_ref = str(layer.get("image", ""))
                        if not image_ref or not (self.package_dir / image_ref).is_file():
                            self.fail(f"{tmj_name}: image layer reference missing: {image_ref}")

        if total_rooms != 95:
            self.fail(f"total room count {total_rooms} != 95")
        if total_instances != 757:
            self.fail(f"total baseline instance count {total_instances} != 757")

        self.summary = {
            "catalogue_objects": len(objects),
            "components": len(components),
            "generation_profiles": len(profiles),
            "rooms": total_rooms,
            "baseline_instances": total_instances,
            "templates": template_summary,
            "tmj_maps_checked": len(TEMPLATES),
            "status": "PASS" if not self.errors else "FAIL",
        }
        return not self.errors

    def _unique_nonempty(self, label: str, values: list[str]) -> None:
        if any(not value for value in values):
            self.fail(f"{label}: empty ID found")
        if len(values) != len(set(values)):
            self.fail(f"{label}: duplicate IDs found")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--package-dir", type=Path, default=Path(__file__).resolve().parent)
    args = parser.parse_args()
    validator = Validator(args.package_dir.resolve())
    passed = validator.run()
    print(json.dumps(validator.summary, indent=2, sort_keys=True))
    if validator.errors:
        print("\nVALIDATION ERRORS:")
        for error in validator.errors:
            print(f"- {error}")
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
