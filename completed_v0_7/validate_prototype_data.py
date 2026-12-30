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
    "map_001_clinical_diagnostic_floor": (37, 254, "map_001_clinical_diagnostic_floor_geometry.json", "map_001_clinical_diagnostic_floor.tmj"),
    "map_002_outpatient_clinic_floor": (44, 274, "map_002_outpatient_clinic_floor_geometry.json", "map_002_outpatient_clinic_floor.tmj"),
    "map_003_inpatient_rehabilitation_floor": (29, 299, "map_003_inpatient_rehabilitation_floor_geometry.json", "map_003_inpatient_rehabilitation_floor.tmj"),
}


class Validator:
    def __init__(self, package_dir: Path) -> None:
        self.package_dir = package_dir
        self.errors: list[str] = []
        self.warnings: list[str] = []
        self.summary: dict[str, Any] = {}

    def fail(self, message: str) -> None:
        self.errors.append(message)

    def warn(self, message: str) -> None:
        self.warnings.append(message)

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
        template_index_doc = self.load_json("template_index.json")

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

        placement_policy = self.load_json("map_placement_policy.json")
        placement_rules = placement_policy.get("rules", {})
        if placement_policy.get("status") != "owner_approved":
            self.fail("map_placement_policy.json: status must be owner_approved")
        for key in ("any_object_any_square",):
            if placement_rules.get(key) is not True:
                self.fail(f"map_placement_policy.json: {key} must be true")
        for key in ("room_type_is_placement_gate", "home_room_is_placement_gate", "room_zone_is_placement_gate", "corridor_or_open_area_is_placement_gate", "authored_baseline_positions_are_reserved", "authored_baseline_positions_are_permanent", "built_in_or_architectural_catalogue_objects_are_location_locked", "mounted_objects_require_a_wall_or_ceiling_to_be_eligible"):
            if placement_rules.get(key) is not False:
                self.fail(f"map_placement_policy.json: {key} must be false")
        if placement_rules.get("all_cardinal_rotations_allowed") is not True:
            self.fail("map_placement_policy.json: all cardinal rotations must be allowed")
        if placement_rules.get("mounted_objects_may_be_placed_in_detached_floor_state") is not True:
            self.fail("map_placement_policy.json: detached placement for mounted objects must be allowed")
        profile_by_id = {str(row.get("object_id", "")): row for row in profiles if isinstance(row, dict)}
        for oid, profile in profile_by_id.items():
            eligibility = profile.get("eligibility", {})
            placement = profile.get("placement", {})
            if eligibility.get("allowed_room_types") != ["*"] or eligibility.get("excluded_room_types") != []:
                self.fail(f"{oid}: unrestricted placement requires wildcard room eligibility and no exclusions")
            if placement.get("allowed_zones") != ["any_map_square"] or placement.get("anchor_modes") != ["any_grid_square"]:
                self.fail(f"{oid}: placement must permit every map square")
            if placement.get("allowed_rotations") != [0, 90, 180, 270]:
                self.fail(f"{oid}: all cardinal rotations must be allowed")
            if placement.get("status") != "owner_approved_unrestricted_map_placement":
                self.fail(f"{oid}: unrestricted placement status missing")
            if profile.get("relocation", {}).get("destination_eligibility", "").find("any_map_square") < 0:
                self.fail(f"{oid}: relocation destination must be any map square")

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
        template_index_rows = template_index_doc.get("templates", [])
        template_index_map = {
            str(row.get("id", "")): row
            for row in template_index_rows
            if isinstance(row, dict)
        }
        if set(template_index_map) != set(TEMPLATES):
            self.fail("template_index.json IDs do not match the three prototype templates")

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
            room_id_set = set(geometry_ids)
            walls = geometry.get("walls", [])
            wall_ids: set[str] = set()
            duplicate_openings = 0
            out_of_wall_openings = 0
            for wall in walls if isinstance(walls, list) else []:
                if not isinstance(wall, dict):
                    self.fail(f"{geometry_name}: non-object wall record")
                    continue
                wall_id = str(wall.get("id", ""))
                if not wall_id or wall_id in wall_ids:
                    self.fail(f"{geometry_name}: empty or duplicate wall ID {wall_id}")
                wall_ids.add(wall_id)
                if str(wall.get("room_id", "")) not in room_id_set:
                    self.fail(f"{geometry_name}: wall {wall_id} references unknown room")
                coords = [wall.get("x1"), wall.get("y1"), wall.get("x2"), wall.get("y2")]
                if not all(self.finite_number(value) for value in coords):
                    self.fail(f"{geometry_name}: wall {wall_id} has invalid coordinates")
                    continue
                x1, y1, x2, y2 = (float(value) for value in coords)
                horizontal = math.isclose(y1, y2, abs_tol=1e-8) and not math.isclose(x1, x2, abs_tol=1e-8)
                vertical = math.isclose(x1, x2, abs_tol=1e-8) and not math.isclose(y1, y2, abs_tol=1e-8)
                if not (horizontal or vertical):
                    self.fail(f"{geometry_name}: wall {wall_id} is not a non-zero axis-aligned segment")
                if not self.finite_number(wall.get("thickness")) or float(wall["thickness"]) <= 0.0:
                    self.fail(f"{geometry_name}: wall {wall_id} has invalid thickness")
                low, high = (min(x1, x2), max(x1, x2)) if horizontal else (min(y1, y2), max(y1, y2))
                seen_openings: set[tuple[float, float]] = set()
                for opening in wall.get("openings", []):
                    if not isinstance(opening, dict) or not self.finite_number(opening.get("center")) or not self.finite_number(opening.get("width")) or float(opening["width"]) <= 0.0:
                        self.fail(f"{geometry_name}: wall {wall_id} has malformed opening")
                        continue
                    key = (float(opening["center"]), float(opening["width"]))
                    if key in seen_openings:
                        duplicate_openings += 1
                    seen_openings.add(key)
                    if key[0] - key[1] / 2.0 < low - 1e-6 or key[0] + key[1] / 2.0 > high + 1e-6:
                        out_of_wall_openings += 1
            if duplicate_openings:
                self.warn(f"{geometry_name}: {duplicate_openings} exact duplicate opening records retained for owner review")
            if out_of_wall_openings:
                self.warn(f"{geometry_name}: {out_of_wall_openings} opening spans extend beyond their wall segments; geometry unchanged")
            map_bounds = geometry.get("map_bounds", {})
            if not isinstance(map_bounds, dict) or not all(self.finite_number(map_bounds.get(k)) for k in ("x", "y", "width", "height")):
                self.fail(f"{geometry_name}: explicit map_bounds are missing or invalid")
            else:
                bx, by = float(map_bounds["x"]), float(map_bounds["y"])
                bw, bh = float(map_bounds["width"]), float(map_bounds["height"])
                if bw <= 0.0 or bh <= 0.0:
                    self.fail(f"{geometry_name}: map_bounds have non-positive dimensions")
                for room in geometry_rooms:
                    if not isinstance(room, dict):
                        continue
                    rx, ry = float(room.get("x", 0.0)), float(room.get("y", 0.0))
                    rw, rh = float(room.get("width", 0.0)), float(room.get("height", 0.0))
                    if rx < bx - 1e-6 or ry < by - 1e-6 or rx + rw > bx + bw + 1e-6 or ry + rh > by + bh + 1e-6:
                        self.fail(f"{geometry_name}: room {room.get('id')} extends beyond map_bounds")
            doors = geometry.get("doors", [])
            door_ids: set[str] = set()
            door_covered_rooms: set[str] = set()
            for door in doors if isinstance(doors, list) else []:
                if not isinstance(door, dict):
                    self.fail(f"{geometry_name}: non-object door record")
                    continue
                door_id = str(door.get("id", ""))
                if not door_id or door_id in door_ids:
                    self.fail(f"{geometry_name}: empty or duplicate door ID {door_id}")
                door_ids.add(door_id)
                if str(door.get("room_a", "")) not in room_id_set:
                    self.fail(f"{geometry_name}: door {door_id} has unknown room_a")
                else:
                    door_covered_rooms.add(str(door.get("room_a", "")))
                room_b = door.get("room_b")
                if room_b is not None and str(room_b) not in room_id_set:
                    self.fail(f"{geometry_name}: door {door_id} has unknown room_b")
                elif room_b is not None:
                    door_covered_rooms.add(str(room_b))
                corridor_id = door.get("corridor_id")
                if corridor_id is not None:
                    corridor_rows = geometry.get("corridors", [])
                    corridor = next((row for row in corridor_rows if isinstance(row, dict) and str(row.get("id", "")) == str(corridor_id)), None)
                    if corridor is None:
                        self.fail(f"{geometry_name}: door {door_id} references unknown corridor {corridor_id}")
                    else:
                        cx, cy = float(corridor.get("x", 0.0)), float(corridor.get("y", 0.0))
                        cr, cb = cx + float(corridor.get("width", 0.0)), cy + float(corridor.get("height", 0.0))
                        dx, dy = float(door.get("x", 0.0)), float(door.get("y", 0.0))
                        tolerance = 0.25
                        on_boundary = (
                            (abs(dy - cy) <= tolerance or abs(dy - cb) <= tolerance) and cx - tolerance <= dx <= cr + tolerance
                        ) or (
                            (abs(dx - cx) <= tolerance or abs(dx - cr) <= tolerance) and cy - tolerance <= dy <= cb + tolerance
                        )
                        if not on_boundary:
                            self.fail(f"{geometry_name}: door {door_id} does not physically meet corridor {corridor_id}")
                if not all(self.finite_number(door.get(field)) for field in ("x", "y", "width")) or float(door.get("width", 0.0)) <= 0.0:
                    self.fail(f"{geometry_name}: door {door_id} has invalid position/width")
                    continue
                candidates = []
                for wall in walls if isinstance(walls, list) else []:
                    if not isinstance(wall, dict) or str(wall.get("room_id", "")) != str(door.get("room_a", "")):
                        continue
                    x1, y1, x2, y2 = (float(wall.get(k, 0.0)) for k in ("x1", "y1", "x2", "y2"))
                    horizontal = math.isclose(y1, y2, abs_tol=1e-8)
                    if horizontal:
                        along = min(x1, x2) - 0.15 <= float(door["x"]) <= max(x1, x2) + 0.15
                        distance = abs(float(door["y"]) - y1)
                        center = float(door["x"])
                        low, high = min(x1, x2), max(x1, x2)
                    else:
                        along = min(y1, y2) - 0.15 <= float(door["y"]) <= max(y1, y2) + 0.15
                        distance = abs(float(door["x"]) - x1)
                        center = float(door["y"])
                        low, high = min(y1, y2), max(y1, y2)
                    if along:
                        candidates.append((distance, wall, center, low, high))
                candidates.sort(key=lambda item: item[0])
                if not candidates or candidates[0][0] > 0.3:
                    self.fail(f"{geometry_name}: door {door_id} does not lie on a wall belonging to room_a")
                    continue
                _, wall, center, low, high = candidates[0]
                half_width = float(door["width"]) / 2.0
                if center - half_width < low - 1e-6 or center + half_width > high + 1e-6:
                    self.fail(f"{geometry_name}: door {door_id} extends beyond wall {wall.get('id')}")
                    continue
                matching = [
                    opening for opening in wall.get("openings", [])
                    if isinstance(opening, dict)
                    and self.finite_number(opening.get("center"))
                    and self.finite_number(opening.get("width"))
                    and abs(float(opening["center"]) - center) <= 0.05
                    and abs(float(opening["width"]) - float(door["width"])) <= 0.05
                ]
                if not matching:
                    self.fail(f"{geometry_name}: door {door_id} has no matching opening in wall {wall.get('id')}")
            for room_id in sorted(room_id_set - door_covered_rooms):
                self.fail(f"{geometry_name}: room {room_id} has no door record")
            for connection in geometry.get("connections", []):
                if not isinstance(connection, dict):
                    self.fail(f"{geometry_name}: non-object connection record")
                    continue
                source_room = str(connection.get("room_id", ""))
                if source_room not in room_id_set:
                    self.fail(f"{geometry_name}: connection references unknown room {source_room}")
                for linked_room in connection.get("connected_room_ids", []):
                    if str(linked_room) not in room_id_set:
                        self.fail(f"{geometry_name}: connection from {source_room} references unknown room {linked_room}")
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
            corridors = geometry.get("corridors", [])
            if not isinstance(corridors, list) or not corridors:
                self.fail(f"{geometry_name}: corridor annotations are missing")
                corridors = []
            for corridor in corridors:
                if not isinstance(corridor, dict):
                    self.fail(f"{geometry_name}: non-object corridor record")
                    continue
                dims = [corridor.get(k) for k in ("x", "y", "width", "height")]
                if not all(self.finite_number(v) for v in dims) or float(dims[2]) <= 0.0 or float(dims[3]) <= 0.0:
                    self.fail(f"{geometry_name}: corridor {corridor.get('id')} has invalid dimensions")
                    continue
                cx, cy, cw, ch = (float(v) for v in dims)
                for room in geometry_rooms:
                    if not isinstance(room, dict):
                        continue
                    rx, ry = float(room.get("x", 0.0)), float(room.get("y", 0.0))
                    rw, rh = float(room.get("width", 0.0)), float(room.get("height", 0.0))
                    overlap_x = min(cx + cw, rx + rw) - max(cx, rx)
                    overlap_y = min(cy + ch, ry + rh) - max(cy, ry)
                    if overlap_x > 0.1 and overlap_y > 0.1:
                        self.fail(f"{geometry_name}: corridor {corridor.get('id')} overlaps room {room.get('id')}")
            connections = geometry.get("connections", [])
            if not isinstance(connections, list):
                self.fail(f"{geometry_name}: connections must be a list")
                connections = []
            connection_map: dict[str, set[str]] = {}
            for connection in connections:
                if not isinstance(connection, dict):
                    self.fail(f"{geometry_name}: non-object connection record")
                    continue
                source_id = str(connection.get("room_id", ""))
                targets = connection.get("connected_room_ids", [])
                if source_id not in set(geometry_ids):
                    self.fail(f"{geometry_name}: connection references unknown source room {source_id}")
                    continue
                if not isinstance(targets, list):
                    self.fail(f"{geometry_name}: connection targets for {source_id} must be a list")
                    continue
                connection_map[source_id] = set(str(target) for target in targets)
            for room_id in set(geometry_ids):
                if room_id not in connection_map:
                    self.fail(f"{geometry_name}: room {room_id} has no connection record")
            door_pairs = {
                tuple(sorted((str(door.get("room_a", "")), str(door.get("room_b", "")))))
                for door in geometry.get("doors", [])
                if isinstance(door, dict) and door.get("room_b")
            }
            for source_id, targets in connection_map.items():
                for target_id in targets:
                    if target_id not in set(geometry_ids):
                        self.fail(f"{geometry_name}: connection {source_id} references unknown room {target_id}")
                        continue
                    if source_id not in connection_map.get(target_id, set()):
                        self.fail(f"{geometry_name}: connection {source_id} -> {target_id} is not reciprocal")
                    if tuple(sorted((source_id, target_id))) not in door_pairs:
                        self.fail(f"{geometry_name}: connection {source_id} -> {target_id} has no matching interior door")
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
            corridor_records = template.get("corridor_furnishings", [])
            if not isinstance(corridor_records, list):
                self.fail(f"{template_id}: corridor_furnishings must be an array")
                corridor_records = []
            corridor_by_id = {
                str(row.get("id", "")): row
                for row in geometry.get("corridors", [])
                if isinstance(row, dict)
            }
            for item in corridor_records:
                if not isinstance(item, dict):
                    self.fail(f"{template_id}: non-object corridor furnishing record")
                    continue
                iid = str(item.get("instance_id", ""))
                if not iid or iid in global_instance_ids:
                    self.fail(f"empty or duplicate baseline instance ID: {iid}")
                global_instance_ids.add(iid)
                if str(item.get("object_id", "")) not in object_set:
                    self.fail(f"{iid}: unresolved corridor catalogue object {item.get('object_id')}")
                corridor_id = str(item.get("corridor_id", ""))
                corridor = corridor_by_id.get(corridor_id)
                position = item.get("world_position")
                if corridor is None:
                    self.fail(f"{iid}: unresolved geometry corridor {corridor_id}")
                elif not isinstance(position, dict) or not self.finite_number(position.get("x")) or not self.finite_number(position.get("y")):
                    self.fail(f"{iid}: missing or non-numeric world_position")
                else:
                    px, py = float(position["x"]), float(position["y"])
                    if not (float(corridor.get("x", 0.0)) <= px <= float(corridor.get("x", 0.0)) + float(corridor.get("width", 0.0)) and float(corridor.get("y", 0.0)) <= py <= float(corridor.get("y", 0.0)) + float(corridor.get("height", 0.0))):
                        self.fail(f"{iid}: world_position lies outside corridor/open-use area {corridor_id}")
                if str(item.get("placement_class", "")) not in {"wall_adjacent", "ceiling"}:
                    self.fail(f"{iid}: corridor fixture must be wall_adjacent or ceiling mounted")
            if set(manifest_ids) != set(geometry_ids):
                self.fail(f"{template_id}: manifest/geometry room IDs differ: missing geometry={sorted(set(manifest_ids)-set(geometry_ids))}, extra geometry={sorted(set(geometry_ids)-set(manifest_ids))}")
            if len(rooms) != expected_rooms:
                self.fail(f"{template_id}: room count {len(rooms)} != {expected_rooms}")
            if instance_count != expected_instances:
                self.fail(f"{template_id}: baseline instance count {instance_count} != {expected_instances}")
            total_rooms += len(rooms)
            total_instances += instance_count
            template_summary[template_id] = {"rooms": len(rooms), "baseline_instances": instance_count, "corridor_furnishings": len(corridor_records)}

            tmj = self.load_json(tmj_name)
            room_layers = [
                layer for layer in tmj.get("layers", [])
                if isinstance(layer, dict) and layer.get("type") == "objectgroup"
            ]
            if len(room_layers) != 1:
                self.fail(f"{tmj_name}: expected exactly one room annotation object layer")
            else:
                tmj_rooms = room_layers[0].get("objects", [])
                tmj_by_id: dict[str, dict[str, Any]] = {}
                for obj in tmj_rooms:
                    if not isinstance(obj, dict):
                        self.fail(f"{tmj_name}: non-object room annotation")
                        continue
                    props = {
                        str(prop.get("name", "")): prop.get("value")
                        for prop in obj.get("properties", [])
                        if isinstance(prop, dict)
                    }
                    rid = str(props.get("room_id", ""))
                    if not rid or rid in tmj_by_id:
                        self.fail(f"{tmj_name}: empty or duplicate Tiled room_id {rid}")
                    tmj_by_id[rid] = obj
                if set(tmj_by_id) != room_id_set:
                    self.fail(
                        f"{tmj_name}: Tiled/geometry room IDs differ: "
                        f"missing Tiled={sorted(room_id_set-set(tmj_by_id))}, "
                        f"extra Tiled={sorted(set(tmj_by_id)-room_id_set)}"
                    )
                for geometry_room in geometry_rooms:
                    if not isinstance(geometry_room, dict):
                        continue
                    rid = str(geometry_room.get("id", ""))
                    obj = tmj_by_id.get(rid)
                    if obj is None:
                        continue
                    if str(obj.get("name", "")) != str(geometry_room.get("name", "")):
                        self.fail(f"{tmj_name}: Tiled room {rid} name differs from geometry")
                    for tmj_key, geometry_key in (("x", "x"), ("y", "y"), ("width", "width"), ("height", "height")):
                        expected = float(geometry_room.get(geometry_key, 0.0)) * 16.0
                        actual = obj.get(tmj_key)
                        if not self.finite_number(actual) or abs(float(actual) - expected) > 0.02:
                            self.fail(f"{tmj_name}: Tiled room {rid} {tmj_key} is not synchronized with geometry")
            width, height = tmj.get("width"), tmj.get("height")
            floor_row = floor_template_map.get(template_id, {})
            index_row = template_index_map.get(template_id, {})
            if floor_row:
                if floor_row.get("width_tiles") != width or floor_row.get("height_tiles") != height:
                    self.fail(f"{template_id}: floor_templates dimensions disagree with {tmj_name}")
                if floor_row.get("tile_pixels") != tmj.get("tilewidth") or tmj.get("tilewidth") != tmj.get("tileheight"):
                    self.fail(f"{template_id}: floor_templates tile pixel size disagrees with {tmj_name}")
                floor_rooms = floor_row.get("rooms", [])
                floor_by_id = {
                    str(row.get("id", "")): row
                    for row in floor_rooms
                    if isinstance(row, dict)
                }
                if set(floor_by_id) != room_id_set:
                    self.fail(f"{template_id}: floor_templates/geometry room IDs differ")
                for geometry_room in geometry_rooms:
                    if not isinstance(geometry_room, dict):
                        continue
                    rid = str(geometry_room.get("id", ""))
                    floor_room = floor_by_id.get(rid)
                    if floor_room is None:
                        continue
                    if str(floor_room.get("name", "")) != str(geometry_room.get("name", "")):
                        self.fail(f"{template_id}: floor_templates room {rid} name differs from geometry")
                    for key in ("x", "y", "width", "height"):
                        expected = float(geometry_room.get(key, 0.0)) * 16.0
                        actual = floor_room.get(key)
                        if not self.finite_number(actual) or abs(float(actual) - expected) > 0.2:
                            self.fail(f"{template_id}: floor_templates room {rid} {key} is not synchronized with geometry")
            if index_row:
                if Path(str(index_row.get("file", ""))).name != tmj_name:
                    self.fail(f"{template_id}: template_index TMJ path disagrees with expected file")
                if floor_row and Path(str(index_row.get("source_file", ""))).name != Path(str(floor_row.get("source_image", ""))).name:
                    self.fail(f"{template_id}: template_index source image disagrees with floor_templates")
            if not isinstance(width, int) or not isinstance(height, int):
                self.fail(f"{tmj_name}: map width/height must be integers")
            else:
                for layer in tmj.get("layers", []):
                    if isinstance(layer, dict) and layer.get("type") == "tilelayer":
                        if layer.get("width") != width or layer.get("height") != height:
                            self.fail(f"{tmj_name}: tile layer {layer.get('name')} dimensions do not match map")
                    if isinstance(layer, dict) and layer.get("type") == "imagelayer":
                        image_ref = str(layer.get("image", ""))
                        image_path = self.package_dir / image_ref
                        if not image_ref or not image_path.is_file():
                            self.fail(f"{tmj_name}: image layer reference missing: {image_ref}")
                        elif image_path.suffix.lower() == ".webp":
                            try:
                                signature = image_path.read_bytes()[:12]
                            except OSError as exc:
                                self.fail(f"{tmj_name}: cannot read image layer {image_ref}: {exc}")
                            else:
                                if len(signature) < 12 or signature[:4] != b"RIFF" or signature[8:12] != b"WEBP":
                                    self.fail(f"{tmj_name}: {image_ref} does not contain a WebP RIFF signature")
                        if floor_row and Path(str(floor_row.get("source_image", ""))).name != image_ref:
                            self.fail(f"{template_id}: floor_templates source_image disagrees with {tmj_name}")

        if total_rooms != 110:
            self.fail(f"total room count {total_rooms} != 110")
        if total_instances != 827:
            self.fail(f"total baseline instance count {total_instances} != 827")

        self.summary = {
            "catalogue_objects": len(objects),
            "components": len(components),
            "generation_profiles": len(profiles),
            "rooms": total_rooms,
            "baseline_instances": total_instances,
            "corridor_furnishing_instances": sum(int(row.get("corridor_furnishings", 0)) for row in template_summary.values()),
            "templates": template_summary,
            "tmj_maps_checked": len(TEMPLATES),
            "geometry_warnings": self.warnings,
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
    if validator.warnings:
        print("\nGEOMETRY WARNINGS (source geometry was not modified):")
        for warning in validator.warnings:
            print(f"- {warning}")
    if validator.errors:
        print("\nVALIDATION ERRORS:")
        for error in validator.errors:
            print(f"- {error}")
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
