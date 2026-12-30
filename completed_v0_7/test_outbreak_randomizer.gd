extends SceneTree

const Randomizer = preload("res://completed_v0_7/outbreak_randomizer.gd")
const TEMPLATE_IDS := [
	"map_001_clinical_diagnostic_floor",
	"map_002_outpatient_clinic_floor",
	"map_003_inpatient_rehabilitation_floor"
]
const GEOMETRY_FILES := [
	"map_001_clinical_diagnostic_floor_geometry.json",
	"map_002_outpatient_clinic_floor_geometry.json",
	"map_003_inpatient_rehabilitation_floor_geometry.json"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest := _read_json("res://completed_v0_7/room_furnishing_manifest.json")
	var spawn_data := _read_json("res://completed_v0_7/character_spawn_positions.json")
	var failures: Array[String] = []
	if manifest.is_empty() or spawn_data.is_empty():
		failures.append("Required manifest or character spawn file did not load.")
	for index in range(TEMPLATE_IDS.size()):
		var template_id: String = TEMPLATE_IDS[index]
		var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
		var geometry := _read_json("res://completed_v0_7/" + GEOMETRY_FILES[index])
		var first: Dictionary = _generate(template_id, template_data, geometry, spawn_data, 20261230)
		var second: Dictionary = _generate(template_id, template_data, geometry, spawn_data, 20261230)
		if JSON.stringify(first) != JSON.stringify(second):
			failures.append(template_id + ": same-seed output is not deterministic.")
		if int(first.get("event_count", -1)) != int(template_data.get("room_count", -2)):
			failures.append(template_id + ": not every authored room received exactly one event.")
		var seen_rooms: Dictionary = {}
		for event in first.get("events", []):
			var rid := String(event.get("room_id", ""))
			if seen_rooms.has(rid):
				failures.append(template_id + ": room processed more than once: " + rid)
			seen_rooms[rid] = true
		if seen_rooms.size() != int(template_data.get("room_count", -1)):
			failures.append(template_id + ": room traversal omitted authored rooms.")
		var baseline_count := 0
		var baseline_ids: Dictionary = {}
		for room in template_data.get("rooms", []):
			for item in room.get("objects", []):
				baseline_count += 1
				baseline_ids[String(item.get("instance_id", ""))] = true
		for corridor_item in template_data.get("corridor_furnishings", []):
			baseline_count += 1
			baseline_ids[String(corridor_item.get("instance_id", ""))] = true
		if int(first.get("baseline_object_instance_count", -1)) != baseline_count:
			failures.append(template_id + ": baseline inventory count changed.")
		for instance_id in first.get("object_overlays", {}).keys():
			if not baseline_ids.has(String(instance_id)):
				failures.append(template_id + ": overlay references a non-baseline object.")
		var character_ids: Dictionary = {}
		for character in first.get("characters", []):
			var cid := String(character.get("id", ""))
			if cid.is_empty() or character_ids.has(cid):
				failures.append(template_id + ": missing or duplicate character ID: " + cid)
			character_ids[cid] = true
		var spawn_count := spawn_data.get("templates", {}).get(template_id, {}).get("characters", []).size()
		if character_ids.size() != spawn_count:
			failures.append(template_id + ": spawn-position records were lost.")
	if failures.is_empty():
		print("OUTBREAK RANDOMIZER TESTS: PASS (3 authored maps, seeded repeatability, full room traversal, baseline object identity, spawn identity)")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _generate(template_id: String, template_data: Dictionary, geometry: Dictionary, spawn_data: Dictionary, seed_value: int) -> Dictionary:
	var progress_mutex := Mutex.new()
	var progress := {"stage": "Test starting", "current": 0, "total": 1}
	return Randomizer.new().generate(template_id, template_data, geometry, spawn_data, seed_value, progress_mutex, progress)

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
