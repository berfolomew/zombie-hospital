extends Control

const TEMPLATE_IDS: Array[String] = ["map_001_clinical_diagnostic_floor", "map_002_outpatient_clinic_floor", "map_003_inpatient_rehabilitation_floor"]
const GEOMETRY_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_geometry.json", "map_002_outpatient_clinic_floor_geometry.json", "map_003_inpatient_rehabilitation_floor_geometry.json"]
const IMAGE_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_source.jpg", "map_002_outpatient_clinic_floor_source.jpg", "map_003_inpatient_rehabilitation_floor_source.jpg"]
const PACKAGE: String = "res://completed_v0_7/"
const PROVISIONAL_NOTICE: String = "PROVISIONAL prototype addition rules — not owner approved. Canonical profile nulls are unchanged. Geometry is abstract, so placement/collision cannot be certified."

var objects_by_id: Dictionary = {}
var geometry_by_template: Dictionary = {}
var manifest: Dictionary = {}
var profile_by_id: Dictionary = {}
var generated_additions: Array = []
var current_template_index: int = 0
var is_generated_view: bool = false
var baseline_hash: String = ""
var output: RichTextLabel
var map_view: HospitalMapView
var template_select: OptionButton
var seed_edit: LineEdit
var mode_label: Label
var warning_label: Label
var generation_button: Button

func _ready() -> void:
	_build_ui()
	_load_data()
	_load_template(0)
	_run_internal_validation()

func _build_ui() -> void:
	var outer: VBoxContainer = VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 8)
	add_child(outer)
	var title: Label = Label.new()
	title.text = "ZOMBIE HOSPITAL  |  MAP & FURNISHING PROTOTYPE"
	title.add_theme_font_size_override("font_size", 20)
	outer.add_child(title)
	var controls: HBoxContainer = HBoxContainer.new()
	outer.add_child(controls)
	template_select = OptionButton.new()
	template_select.add_item("Clinical / Diagnostic — 30 rooms")
	template_select.add_item("Outpatient Clinic — 36 rooms")
	template_select.add_item("Inpatient Rehabilitation — 29 rooms")
	template_select.item_selected.connect(_on_template_selected)
	controls.add_child(template_select)
	seed_edit = LineEdit.new()
	seed_edit.placeholder_text = "Seed (integer)"
	seed_edit.text = "314159"
	seed_edit.custom_minimum_size.x = 150.0
	controls.add_child(seed_edit)
	var baseline_button: Button = Button.new()
	baseline_button.text = "Show authored baseline"
	baseline_button.pressed.connect(_show_baseline)
	controls.add_child(baseline_button)
	generation_button = Button.new()
	generation_button.text = "Generate seeded variant"
	generation_button.pressed.connect(_generate)
	controls.add_child(generation_button)
	var export_button: Button = Button.new()
	export_button.text = "Export JSON + report"
	export_button.pressed.connect(_export_result)
	controls.add_child(export_button)
	var content: HBoxContainer = HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(content)
	map_view = HospitalMapView.new()
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_view.custom_minimum_size = Vector2(550.0, 450.0)
	content.add_child(map_view)
	var side: VBoxContainer = VBoxContainer.new()
	side.custom_minimum_size.x = 330.0
	content.add_child(side)
	mode_label = Label.new()
	mode_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(mode_label)
	warning_label = Label.new()
	warning_label.text = PROVISIONAL_NOTICE
	warning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_label.add_theme_color_override("font_color", Color("#ffcb73"))
	side.add_child(warning_label)
	output = RichTextLabel.new()
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.fit_content = false
	output.scroll_active = true
	side.add_child(output)

func _load_data() -> void:
	var object_data: Dictionary = _read_json(PACKAGE + "objects.json")
	for object_variant: Variant in object_data.get("objects", []):
		if object_variant is Dictionary:
			var object_record: Dictionary = object_variant
			objects_by_id[String(object_record.get("id", ""))] = object_record
	manifest = _read_json(PACKAGE + "room_furnishing_manifest.json")
	var profiles: Dictionary = _read_json(PACKAGE + "object_generation_profiles.json")
	for profile_variant: Variant in profiles.get("profiles", []):
		if profile_variant is Dictionary:
			var profile: Dictionary = profile_variant
			profile_by_id[String(profile.get("object_id", ""))] = profile
	for index: int in range(TEMPLATE_IDS.size()):
		geometry_by_template[TEMPLATE_IDS[index]] = _read_json(PACKAGE + GEOMETRY_FILES[index])
	baseline_hash = _baseline_fingerprint()

func _load_template(index: int) -> void:
	current_template_index = clampi(index, 0, TEMPLATE_IDS.size() - 1)
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var geometry: Dictionary = geometry_by_template.get(template_id, {})
	var image_file: String = ProjectSettings.globalize_path(PACKAGE + IMAGE_FILES[current_template_index])
	var source_image: Image = Image.new()
	var image_error: Error = source_image.load(image_file)
	var texture: Texture2D = ImageTexture.create_from_image(source_image) if image_error == OK and not source_image.is_empty() else null
	generated_additions.clear()
	is_generated_view = false
	map_view.furnishings = _items_for_template(template_data)
	map_view.configure(geometry, template_data, texture, true)
	mode_label.text = "BASELINE VIEW\n%s\nRooms: %d  |  authored instances: %d\nUnits: %s (not calibrated)" % [String(template_data.get("title", template_id)), int(template_data.get("room_count", 0)), map_view.furnishings.size(), String(geometry.get("units", "unknown"))]
	output.text = "Loaded template. Baseline ID fingerprint: %s\nSelect Generate for deterministic optional additions. Baseline records remain read-only." % baseline_hash

func _items_for_template(template_data: Dictionary) -> Array:
	var items: Array = []
	for room_variant: Variant in template_data.get("rooms", []):
		if room_variant is Dictionary:
			var room: Dictionary = room_variant
			for item_variant: Variant in room.get("objects", []):
				if item_variant is Dictionary:
					var copy: Dictionary = (item_variant as Dictionary).duplicate(true)
					copy["room_id"] = String(room.get("room_id", ""))
					items.append(copy)
	return items

func _generate() -> void:
	var seed_text: String = seed_edit.text.strip_edges()
	if not seed_text.is_valid_int():
		output.text = "ERROR: Seed must be a signed integer."
		return
	var seed_value: int = seed_text.to_int()
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	generated_additions = _provisional_population(template_data, seed_value)
	var all_items: Array = _items_for_template(template_data)
	for addition: Dictionary in generated_additions:
		all_items.append(addition)
	map_view.furnishings = all_items
	map_view.queue_redraw()
	is_generated_view = true
	mode_label.text = "GENERATED PREVIEW — PROVISIONAL\n%s\nBaseline: %d  |  additions: %d\nSeed: %d" % [String(template_data.get("title", template_id)), _items_for_template(template_data).size(), generated_additions.size(), seed_value]
	output.text = "Seeded provisional population executed. Additions: %d\n\n%s\n\nUnresolved stages are explicitly blocked in the export report: conditions, relocation, mounted detachment, and collision-safe position placement. Baseline unchanged." % [generated_additions.size(), PROVISIONAL_NOTICE]

func _provisional_population(template_data: Dictionary, seed_value: int) -> Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _stage_seed(seed_value, TEMPLATE_IDS[current_template_index], "population")
	var already: Dictionary = {}
	for room_variant: Variant in template_data.get("rooms", []):
		if room_variant is Dictionary:
			var room: Dictionary = room_variant
			for item_variant: Variant in room.get("objects", []):
				if item_variant is Dictionary:
					var baseline_item: Dictionary = item_variant
					already[String(baseline_item.get("room_id", room.get("room_id", ""))) + "|" + String(baseline_item.get("object_id", ""))] = true
	var additions: Array = []
	var object_ids: Array = objects_by_id.keys()
	object_ids.sort()
	for object_id_variant: Variant in object_ids:
		var object_id: String = String(object_id_variant)
		var profile: Dictionary = profile_by_id.get(object_id, {})
		var eligibility: Dictionary = profile.get("eligibility", {})
		var population: Dictionary = profile.get("population", {})
		if eligibility.get("allowed_room_types") != null or population.get("relative_spawn_weight") != null or population.get("max_quantity") != null:
			continue
		var source: Dictionary = objects_by_id.get(object_id, {})
		var home_affinity: String = String(source.get("home_room", ""))
		var matching_rooms: Array = []
		for room_variant: Variant in template_data.get("rooms", []):
			if room_variant is Dictionary:
				var room: Dictionary = room_variant
				if String(room.get("furnishing_profile_id", "")) == home_affinity and not already.has(String(room.get("room_id", "")) + "|" + object_id):
					matching_rooms.append(room)
		if matching_rooms.is_empty():
			continue
		var roll: float = rng.randf()
		if roll >= 0.12:
			continue
		var chosen: Dictionary = matching_rooms[rng.randi_range(0, matching_rooms.size() - 1)]
		var geom_room: Dictionary = _room_geometry(TEMPLATE_IDS[current_template_index], String(chosen.get("room_id", "")))
		var item_id: String = "proto_%d_%s_%s" % [seed_value, object_id, String(chosen.get("room_id", ""))]
		var local_anchor: Dictionary = {"x": 0.5, "y": 0.5}
		var placement_class: String = "interior"
		var placement_type: String = String(source.get("placement_type", "freestanding"))
		if placement_type in ["wall_mounted", "ceiling_mounted", "variable_mounted"]:
			placement_class = "wall_mount_provisional"
		elif placement_type == "architectural":
			continue
		var footprint: Dictionary = {"width": 0.05, "height": 0.05}
		if geom_room.is_empty():
			continue
		var addition: Dictionary = {"instance_id": item_id, "object_id": object_id, "room_id": String(chosen.get("room_id", "")), "position": local_anchor, "rotation_deg": 0, "footprint_normalized": footprint, "placement_class": placement_class, "prototype_only": true, "placement_warning": "position is a provisional room-local visualization anchor, not a collision-safe placement"}
		additions.append(addition)
	return additions

func _stage_seed(user_seed: int, template_id: String, stage: String) -> int:
	var text: String = "%d|%s|%s" % [user_seed, template_id, stage]
	var hashed: int = hash(text)
	return absi(hashed)

func _show_baseline() -> void:
	_load_template(current_template_index)

func _export_result() -> void:
	if not seed_edit.text.strip_edges().is_valid_int():
		output.text = "ERROR: enter an integer seed before export."
		return
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var baseline: Array = _items_for_template(template_data)
	var contents: Dictionary = {"schema": "prototype_export_v1", "template_id": template_id, "seed": seed_edit.text.to_int(), "mode": "provisional_generated" if is_generated_view else "authored_baseline", "geometry_units": String(geometry_by_template[template_id].get("units", "unknown")), "baseline_fingerprint": baseline_hash, "baseline_instances": baseline, "generated_additions": generated_additions.duplicate(true), "report": _report_for_export(template_data)}
	var base: String = "user://prototype_exports"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	var stem: String = "%s_seed_%d" % [template_id, seed_edit.text.to_int()]
	var result_file: FileAccess = FileAccess.open(base + "/" + stem + ".json", FileAccess.WRITE)
	if result_file == null:
		output.text = "ERROR: could not open export path under user://prototype_exports."
		return
	result_file.store_string(JSON.stringify(contents, "\t"))
	var report_file: FileAccess = FileAccess.open(base + "/" + stem + "_report.json", FileAccess.WRITE)
	if report_file != null:
		report_file.store_string(JSON.stringify(_report_for_export(template_data), "\t"))
	output.text = "Exported:\n%s/%s.json\n%s/%s_report.json\nBaseline fingerprint: %s" % [base, stem, base, stem, baseline_hash]

func _report_for_export(template_data: Dictionary) -> Dictionary:
	var geometry: Dictionary = geometry_by_template[TEMPLATE_IDS[current_template_index]]
	return {"status": "provisional_with_blocked_stages" if is_generated_view else "baseline_only", "template_id": TEMPLATE_IDS[current_template_index], "seed": seed_edit.text.to_int(), "rooms": int(template_data.get("room_count", 0)), "baseline_instances": _items_for_template(template_data).size(), "generated_additions": generated_additions.size(), "blocked_stages": ["condition probabilities are null/unapproved", "room_type modifiers unavailable for unclassified manifest source room types", "relocation probabilities and destinations are null/unapproved", "collision-safe placement unsupported by uncalibrated abstract geometry"], "provisional_population_rule": "prototype-only per-object home-room affinity: at most one addition per existing room/object pair, independent seeded roll p=0.12; no canonical data modified", "geometry_units": String(geometry.get("units", "unknown")), "baseline_fingerprint": baseline_hash, "room_type_mapping": "unclassified preserved; furnishing profile used only as a tentative candidate grouping for demo additions"}

func _run_internal_validation() -> void:
	var failures: Array[String] = []
	if objects_by_id.size() != 130:
		failures.append("catalogue size %d != 130" % objects_by_id.size())
	var component_data: Dictionary = _read_json(PACKAGE + "component_library.json")
	if component_data.get("components", []).size() != 40:
		failures.append("component library count mismatch")
	if profile_by_id.size() != objects_by_id.size():
		failures.append("generation profile/catalogue ID count mismatch")
	var global_rooms: int = 0
	var global_objects: int = 0
	for template_id: String in TEMPLATE_IDS:
		var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
		var geometry: Dictionary = geometry_by_template.get(template_id, {})
		var geometry_ids: Dictionary = {}
		for room_variant: Variant in geometry.get("rooms", []):
			if room_variant is Dictionary:
				geometry_ids[String((room_variant as Dictionary).get("id", ""))] = true
		var count: int = 0
		for room_variant: Variant in template_data.get("rooms", []):
			if room_variant is Dictionary:
				var room: Dictionary = room_variant
				global_rooms += 1
				if not geometry_ids.has(String(room.get("room_id", ""))):
					failures.append("room missing from geometry: " + String(room.get("room_id", "")))
				var object_list: Array = room.get("objects", [])
				if int(room.get("object_count", -1)) != object_list.size():
					failures.append("room object_count mismatch: " + String(room.get("room_id", "")))
				count += object_list.size()
				for item_variant: Variant in object_list:
					if item_variant is Dictionary and not objects_by_id.has(String((item_variant as Dictionary).get("object_id", ""))):
						failures.append("missing catalogue object reference")
		global_objects += count
	if global_rooms != 95:
		failures.append("manifest rooms %d != 95" % global_rooms)
	if global_objects != 757:
		failures.append("baseline instances %d != 757" % global_objects)
	if _baseline_fingerprint() != baseline_hash:
		failures.append("baseline fingerprint changed during load")
	output.text = "Runtime validation: %s\nCatalogue: %d/130 | Profiles: %d/130 | Components: 40/40\nBaseline: %d instances / %d rooms\nFingerprint: %s" % ["FAIL: " + "; ".join(failures) if not failures.is_empty() else "PASS", objects_by_id.size(), profile_by_id.size(), global_objects, global_rooms, baseline_hash]

func _baseline_fingerprint() -> String:
	var source: String = ""
	for template_id: String in TEMPLATE_IDS:
		var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
		for room_variant: Variant in template_data.get("rooms", []):
			if room_variant is Dictionary:
				var room: Dictionary = room_variant
				source += String(room.get("room_id", "")) + "|" + String(room.get("source_room_type", "")) + "\n"
				for item_variant: Variant in room.get("objects", []):
					if item_variant is Dictionary:
						var item: Dictionary = item_variant
						source += "%s|%s|%.9f|%.9f|%s|%s\n" % [String(item.get("instance_id", "")), String(item.get("object_id", "")), float(item.get("position", {}).get("x", 0.0)), float(item.get("position", {}).get("y", 0.0)), str(item.get("rotation_deg", 0)), String(item.get("placement_class", ""))]
	return "%08x" % hash(source)

func _room_geometry(template_id: String, room_id: String) -> Dictionary:
	var geometry: Dictionary = geometry_by_template.get(template_id, {})
	for room_variant: Variant in geometry.get("rooms", []):
		if room_variant is Dictionary and String(room_variant.get("id", "")) == room_id:
			return room_variant
	return {}

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Missing required data file: " + path)
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("Invalid JSON object: " + path)
		return {}
	return parsed

func _on_template_selected(index: int) -> void:
	_load_template(index)
	_run_internal_validation()
