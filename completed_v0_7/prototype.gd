extends Control

const TEMPLATE_IDS: Array[String] = ["map_001_clinical_diagnostic_floor", "map_002_outpatient_clinic_floor", "map_003_inpatient_rehabilitation_floor"]
const TEMPLATE_LABELS: Array[String] = ["Clinical / Diagnostic — 37 rooms", "Outpatient Clinic — 44 rooms", "Inpatient Rehabilitation — 29 rooms"]
const GEOMETRY_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_geometry.json", "map_002_outpatient_clinic_floor_geometry.json", "map_003_inpatient_rehabilitation_floor_geometry.json"]
const IMAGE_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_source.webp", "map_002_outpatient_clinic_floor_source.webp", "map_003_inpatient_rehabilitation_floor_source.webp"]
const PACKAGE: String = "res://completed_v0_7/"
const PLACEMENT_NOTICE: String = "Authored maps only. Every catalogue object may be placed on any map square; room identity and room zones never restrict placement. Physical footprint and overlap remain separate checks."

var objects_by_id: Dictionary = {}
var geometry_by_template: Dictionary = {}
var manifest: Dictionary = {}
var spawn_data: Dictionary = {}
var seed_input: LineEdit
var current_template_index: int = 0
var baseline_hash: String = ""
var baseline_snapshot: Dictionary = {}
var last_outbreak_result: Dictionary = {}
var selected_room_data: Dictionary = {}
var data_load_errors: Array[String] = []
var output: RichTextLabel
var map_view: HospitalMapView
var template_select: OptionButton
var mode_label: Label
var warning_label: Label
var room_detail: RichTextLabel
var image_toggle: CheckButton
var footprint_toggle: CheckButton
var labels_toggle: CheckButton
var content_split: SplitContainer
var outbreak_button: Button
var outbreak_thread: Thread
var outbreak_running: bool = false
var outbreak_seed_active: int = 0
var outbreak_template_active: String = ""
var outbreak_progress_mutex: Mutex
var outbreak_progress: Dictionary = {}

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_responsive_layout(size.x)

func _update_responsive_layout(viewport_width: float) -> void:
	if content_split == null:
		return
	var use_vertical_layout: bool = viewport_width < 900.0
	if content_split.vertical != use_vertical_layout:
		content_split.vertical = use_vertical_layout

func _ready() -> void:
	_build_ui()
	_load_data()
	_load_template(0)
	_run_internal_validation()

func _build_ui() -> void:
	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 8)
	outer.add_theme_constant_override("margin_left", 12)
	outer.add_theme_constant_override("margin_right", 12)
	outer.add_theme_constant_override("margin_top", 10)
	outer.add_theme_constant_override("margin_bottom", 10)
	add_child(outer)

	var title := Label.new()
	title.text = "ZOMBIE HOSPITAL  |  MAP & FURNISHING PROTOTYPE"
	title.add_theme_font_size_override("font_size", 20)
	outer.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Fixed authored maps • inspect and export existing object inventories"
	subtitle.add_theme_color_override("font_color", Color("#9eb4c2"))
	outer.add_child(subtitle)

	var controls := HFlowContainer.new()
	controls.add_theme_constant_override("h_separation", 8)
	controls.add_theme_constant_override("v_separation", 6)
	outer.add_child(controls)
	template_select = OptionButton.new()
	for label: String in TEMPLATE_LABELS:
		template_select.add_item(label)
	template_select.item_selected.connect(_on_template_selected)
	template_select.custom_minimum_size.x = 255.0
	controls.add_child(template_select)
	var baseline_button := Button.new()
	baseline_button.text = "Show baseline"
	baseline_button.pressed.connect(_on_template_selected.bind(current_template_index))
	controls.add_child(baseline_button)
	var export_button := Button.new()
	export_button.text = "Export baseline JSON + report"
	export_button.pressed.connect(_export_result)
	controls.add_child(export_button)
	seed_input = LineEdit.new()
	seed_input.placeholder_text = "Seed (blank = new run)"
	seed_input.custom_minimum_size.x = 150.0
	controls.add_child(seed_input)
	outbreak_button = Button.new()
	outbreak_button.text = "Generate outbreak"
	outbreak_button.pressed.connect(_generate_outbreak)
	controls.add_child(outbreak_button)
	var first_person_button := Button.new()
	first_person_button.text = "Enter first-person view"
	first_person_button.tooltip_text = "Walk through the authored Clinical / Diagnostic floor in 3D."
	first_person_button.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://completed_v0_7/first_person_hospital.tscn"))
	controls.add_child(first_person_button)

	var view_controls := HFlowContainer.new()
	view_controls.add_theme_constant_override("h_separation", 12)
	outer.add_child(view_controls)
	image_toggle = CheckButton.new()
	image_toggle.text = "Source-plan reference"
	image_toggle.button_pressed = false
	image_toggle.toggled.connect(_on_view_option_changed)
	view_controls.add_child(image_toggle)
	footprint_toggle = CheckButton.new()
	footprint_toggle.text = "Object footprints"
	footprint_toggle.button_pressed = true
	footprint_toggle.toggled.connect(_on_view_option_changed)
	view_controls.add_child(footprint_toggle)
	labels_toggle = CheckButton.new()
	labels_toggle.text = "Room labels"
	labels_toggle.button_pressed = true
	labels_toggle.toggled.connect(_on_view_option_changed)
	view_controls.add_child(labels_toggle)
	var zoom_out := Button.new()
	zoom_out.text = "−"
	zoom_out.tooltip_text = "Zoom out"
	zoom_out.pressed.connect(func() -> void: map_view.zoom_by(1.0 / 1.25, map_view.size * 0.5))
	view_controls.add_child(zoom_out)
	var zoom_in := Button.new()
	zoom_in.text = "+"
	zoom_in.tooltip_text = "Zoom in"
	zoom_in.pressed.connect(func() -> void: map_view.zoom_by(1.25, map_view.size * 0.5))
	view_controls.add_child(zoom_in)
	var fit_button := Button.new()
	fit_button.text = "Fit map"
	fit_button.pressed.connect(func() -> void: map_view.fit_view())
	view_controls.add_child(fit_button)

	content_split = SplitContainer.new()
	content_split.vertical = size.x < 900.0
	content_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_split.add_theme_constant_override("separation", 12)
	outer.add_child(content_split)
	map_view = HospitalMapView.new()
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_view.custom_minimum_size = Vector2(300.0, 360.0)
	map_view.room_selected.connect(_on_room_selected)
	content_split.add_child(map_view)

	var side_panel := PanelContainer.new()
	side_panel.custom_minimum_size = Vector2(280.0, 260.0)
	side_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_split.add_child(side_panel)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	side_panel.add_child(side)
	mode_label = Label.new()
	mode_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mode_label.add_theme_font_size_override("font_size", 15)
	side.add_child(mode_label)
	var legend := Label.new()
	legend.text = "Legend: gold = interior footprint • blue = wall-adjacent • violet = ceiling • coral = prototype-only"
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.add_theme_color_override("font_color", Color("#b6c6d0"))
	side.add_child(legend)
	warning_label = Label.new()
	warning_label.text = PLACEMENT_NOTICE
	warning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_label.add_theme_color_override("font_color", Color("#ffcb73"))
	side.add_child(warning_label)
	var room_heading := Label.new()
	room_heading.text = "ROOM INSPECTOR"
	room_heading.add_theme_font_size_override("font_size", 14)
	side.add_child(room_heading)
	room_detail = RichTextLabel.new()
	room_detail.custom_minimum_size.y = 135.0
	room_detail.fit_content = false
	room_detail.scroll_active = true
	side.add_child(room_detail)
	var output_heading := Label.new()
	output_heading.text = "VALIDATION / EXPORT"
	output_heading.add_theme_font_size_override("font_size", 14)
	side.add_child(output_heading)
	output = RichTextLabel.new()
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.fit_content = false
	output.scroll_active = true
	side.add_child(output)

func _load_data() -> void:
	objects_by_id.clear()
	geometry_by_template.clear()
	data_load_errors.clear()
	var object_data: Dictionary = _read_json(PACKAGE + "objects.json")
	for object_variant: Variant in object_data.get("objects", []):
		if object_variant is Dictionary:
			var object_record: Dictionary = object_variant
			var object_id: String = String(object_record.get("id", ""))
			if object_id.is_empty() or objects_by_id.has(object_id):
				data_load_errors.append("Invalid or duplicate catalogue ID: " + object_id)
			else:
				objects_by_id[object_id] = object_record
	manifest = _read_json(PACKAGE + "room_furnishing_manifest.json")
	spawn_data = _read_json(PACKAGE + "character_spawn_positions.json")
	for index: int in range(TEMPLATE_IDS.size()):
		geometry_by_template[TEMPLATE_IDS[index]] = _read_json(PACKAGE + GEOMETRY_FILES[index])
		if geometry_by_template[TEMPLATE_IDS[index]].is_empty():
			data_load_errors.append("Geometry unavailable for " + TEMPLATE_IDS[index])
	if manifest.is_empty():
		data_load_errors.append("Furnishing manifest is unavailable or invalid.")
	baseline_snapshot = manifest.duplicate(true)
	baseline_hash = _baseline_fingerprint()

func _load_template(index: int) -> void:
	current_template_index = clampi(index, 0, TEMPLATE_IDS.size() - 1)
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var geometry: Dictionary = geometry_by_template.get(template_id, {})
	var image_file: String = ProjectSettings.globalize_path(PACKAGE + IMAGE_FILES[current_template_index])
	var source_image := Image.new()
	var image_error: Error = source_image.load(image_file)
	var texture: Texture2D = ImageTexture.create_from_image(source_image) if image_error == OK and not source_image.is_empty() else null
	map_view.configure(geometry, template_data, texture, image_toggle.button_pressed)
	last_outbreak_result.clear()
	selected_room_data.clear()
	map_view.show_footprints = footprint_toggle.button_pressed
	map_view.show_room_labels = labels_toggle.button_pressed
	map_view.furnishings = _items_for_template(template_data)
	map_view.queue_redraw()
	var image_status: String = "loaded" if texture != null else "not loaded (Godot import/runtime check required)"
	mode_label.text = "BASELINE VIEW\n%s\nRooms: %d  |  authored instances: %d\nSource image: %s\nGeometry units: %s (not calibrated)" % [String(template_data.get("title", template_id)), int(template_data.get("room_count", 0)), map_view.furnishings.size(), image_status, String(geometry.get("units", "unknown"))]
	room_detail.text = "Select a room on the map to inspect its baseline objects."
	output.text = "Baseline SHA-256: %s\nSelect a room to inspect its contents. Use the mouse wheel to zoom and middle/right drag to pan." % baseline_hash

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
	for corridor_item_variant: Variant in template_data.get("corridor_furnishings", []):
		if corridor_item_variant is Dictionary:
			items.append((corridor_item_variant as Dictionary).duplicate(true))
	return items

func _export_result() -> void:
	if manifest != baseline_snapshot or _baseline_fingerprint() != baseline_hash:
		output.text = "ERROR: authored baseline integrity check failed; export cancelled."
		return
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var baseline: Array = _items_for_template(template_data)
	var geometry: Dictionary = geometry_by_template[template_id]
	var report: Dictionary = {
		"status": "authored_baseline_export",
		"template_id": template_id,
		"rooms": int(template_data.get("room_count", 0)),
		"existing_object_instances": baseline.size(),
		"random_map_generation": false,
		"random_spawning": false,
		"randomization_scope": "future changes may only transform/rearrange instances already present in this authored map",
		"placement_rule": "any catalogue object may be placed on any map square; room identity and room zones are not placement restrictions",
		"geometry_units": String(geometry.get("units", "unknown")),
		"baseline_fingerprint": baseline_hash
	}
	var contents: Dictionary = {
		"schema": "authored_map_baseline_v2",
		"template_id": template_id,
		"mode": "authored_baseline",
		"geometry_units": String(geometry.get("units", "unknown")),
		"baseline_fingerprint": baseline_hash,
		"existing_object_instances": baseline,
		"report": report
	}
	var base: String = "user://prototype_exports"
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		output.text = "ERROR: could not create export directory (code %d)." % directory_error
		return
	var stem: String = "%s_authored_baseline" % template_id
	var json_path: String = base + "/" + stem + ".json"
	var report_path: String = base + "/" + stem + "_report.json"
	var result_file: FileAccess = FileAccess.open(json_path, FileAccess.WRITE)
	if result_file == null:
		output.text = "ERROR: could not open result export path. Error code: %d" % FileAccess.get_open_error()
		return
	result_file.store_string(JSON.stringify(contents, "\t"))
	result_file.flush()
	result_file.close()
	var report_file: FileAccess = FileAccess.open(report_path, FileAccess.WRITE)
	if report_file == null:
		output.text = "PARTIAL EXPORT: baseline JSON saved, but report file could not be opened. Error code: %d" % FileAccess.get_open_error()
		return
	report_file.store_string(JSON.stringify(report, "\t"))
	report_file.flush()
	report_file.close()
	output.text = "AUTHORED BASELINE EXPORT COMPLETE\n%s\n%s\n\nBaseline fingerprint: %s" % [json_path, report_path, baseline_hash]


func _generate_outbreak() -> void:
	if outbreak_running:
		return
	if manifest.is_empty() or spawn_data.is_empty():
		output.text = "ERROR: authored map or character starting-position data is unavailable."
		return
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var geometry: Dictionary = geometry_by_template.get(template_id, {})
	var seed_value: int
	if seed_input.text.strip_edges().is_empty():
		seed_value = int(Time.get_ticks_usec() % 2147483647)
	else:
		if not seed_input.text.strip_edges().is_valid_int():
			output.text = "ERROR: seed must be a whole number."
			return
		seed_value = int(seed_input.text.strip_edges())
	outbreak_thread = Thread.new()
	outbreak_seed_active = seed_value
	outbreak_template_active = template_id
	outbreak_running = true
	outbreak_progress_mutex = Mutex.new()
	outbreak_progress = {"stage": "Starting simulation", "current": 0, "total": 1}
	outbreak_button.disabled = true
	template_select.disabled = true
	output.text = "GENERATING OUTBREAK\nSeed: %d\nPreparing room graph, character placements, and event propagation...\nThe interface remains responsive while the simulation runs." % seed_value
	var start_error: Error = outbreak_thread.start(Callable(self, "_generate_outbreak_worker").bind(template_id, template_data.duplicate(true), geometry.duplicate(true), spawn_data.duplicate(true), seed_value, outbreak_progress_mutex, outbreak_progress))
	if start_error != OK:
		outbreak_running = false
		outbreak_button.disabled = false
		template_select.disabled = false
		outbreak_thread = null
		output.text = "ERROR: could not start background simulation (code %d)." % start_error

func _generate_outbreak_worker(template_id: String, template_data: Dictionary, geometry: Dictionary, worker_spawn_data: Dictionary, seed_value: int, progress_mutex: Mutex, progress: Dictionary) -> Dictionary:
	var randomizer := OutbreakRandomizer.new()
	return randomizer.generate(template_id, template_data, geometry, worker_spawn_data, seed_value, progress_mutex, progress)

func _process(_delta: float) -> void:
	if not outbreak_running or outbreak_thread == null:
		return
	if outbreak_thread.is_alive():
		outbreak_progress_mutex.lock()
		var stage: String = String(outbreak_progress.get("stage", "Working"))
		var current: int = int(outbreak_progress.get("current", 0))
		var total: int = int(outbreak_progress.get("total", 0))
		outbreak_progress_mutex.unlock()
		var progress_line: String = "%s — %d / %d" % [stage, current, total] if total > 0 else stage
		output.text = "GENERATING OUTBREAK\\nSeed: %d\\n%s\\nThe interface remains responsive while the simulation runs." % [outbreak_seed_active, progress_line]
		return
	var result_variant: Variant = outbreak_thread.wait_to_finish()
	outbreak_thread = null
	outbreak_running = false
	outbreak_button.disabled = false
	template_select.disabled = false
	if not result_variant is Dictionary:
		output.text = "ERROR: background simulation returned an invalid result."
		return
	_finish_outbreak(result_variant)

func _finish_outbreak(result: Dictionary) -> void:
	var template_id: String = outbreak_template_active
	var seed_value: int = outbreak_seed_active
	last_outbreak_result = result
	if not selected_room_data.is_empty():
		_on_room_selected(selected_room_data)
	var base: String = "user://prototype_exports"
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		output.text = "ERROR: simulation completed, but export directory creation failed (code %d)." % directory_error
		return
	var path: String = base + "/%s_outbreak_seed_%d.json" % [template_id, seed_value]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		output.text = "ERROR: simulation completed, but export could not be opened (code %d)." % FileAccess.get_open_error()
		return
	file.store_string(JSON.stringify(result, "\t"))
	file.flush()
	file.close()
	var infected := 0
	var victims := 0
	for character_variant in result.get("characters", []):
		if not character_variant is Dictionary:
			continue
		var character: Dictionary = character_variant
		if character.get("state", "") == "infected":
			infected += 1
		elif character.get("state", "") == "victim":
			victims += 1
	output.text = "OUTBREAK SIMULATION COMPLETE\nSeed: %d\nPatient zero: %s\nRooms processed: %d\nCharacters: %d (infected: %d, victims: %d)\nObject overlays: %d\n\nExport: %s\n\nThe authored map and its 967-instance display inventory (922 room + 45 corridor) remain unchanged." % [seed_value, result.get("patient_zero_room_id", ""), result.get("event_count", 0), result.get("character_count", 0), infected, victims, result.get("object_overlays", {}).size(), path]

func _exit_tree() -> void:
	if outbreak_thread != null:
		outbreak_thread.wait_to_finish()
		outbreak_thread = null
	outbreak_running = false

func _run_internal_validation() -> void:
	var failures: Array[String] = data_load_errors.duplicate()
	var component_ids: Dictionary = {}
	var component_data: Dictionary = _read_json(PACKAGE + "component_library.json")
	for component_variant: Variant in component_data.get("components", []):
		if component_variant is Dictionary:
			var component: Dictionary = component_variant
			var component_id: String = String(component.get("id", ""))
			if component_id.is_empty() or component_ids.has(component_id):
				failures.append("invalid or duplicate component ID: " + component_id)
			else:
				component_ids[component_id] = true
	if component_ids.size() != 40:
		failures.append("component library count mismatch: %d != 40" % component_ids.size())
	var object_ids_seen: Dictionary = {}
	var object_records: Array = _read_json(PACKAGE + "objects.json").get("objects", [])
	for object_variant: Variant in object_records:
		if object_variant is Dictionary:
			var object_record: Dictionary = object_variant
			var object_id: String = String(object_record.get("id", ""))
			if object_id.is_empty() or object_ids_seen.has(object_id):
				failures.append("invalid or duplicate catalogue object ID: " + object_id)
			object_ids_seen[object_id] = true
			for component_id_variant: Variant in object_record.get("component_ids", []):
				if not component_ids.has(String(component_id_variant)):
					failures.append("unknown component reference: %s -> %s" % [object_id, String(component_id_variant)])
			for part_variant: Variant in object_record.get("component_parts", []):
				if part_variant is Dictionary and not component_ids.has(String(part_variant.get("component_id", ""))):
					failures.append("unknown component part reference: %s -> %s" % [object_id, String(part_variant.get("component_id", ""))])
	if objects_by_id.size() != 139:
		failures.append("catalogue size %d != 139" % objects_by_id.size())

	var placement_policy: Dictionary = _read_json(PACKAGE + "map_placement_policy.json")
	var placement_rules: Dictionary = placement_policy.get("rules", {})
	if placement_policy.get("status") != "owner_approved" or placement_rules.get("any_object_any_square") != true:
		failures.append("map-wide unrestricted placement policy is missing or invalid")
	for rule_key: String in ["room_type_is_placement_gate", "home_room_is_placement_gate", "room_zone_is_placement_gate", "corridor_or_open_area_is_placement_gate", "authored_baseline_positions_are_reserved", "authored_baseline_positions_are_permanent", "built_in_or_architectural_catalogue_objects_are_location_locked", "mounted_objects_require_a_wall_or_ceiling_to_be_eligible"]:
		if placement_rules.get(rule_key) != false:
			failures.append("placement restriction is enabled: " + rule_key)

	var instance_ids_seen: Dictionary = {}
	var geometry_room_ids_seen: Dictionary = {}
	var global_rooms: int = 0
	var global_objects: int = 0
	for template_id: String in TEMPLATE_IDS:
		var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
		var geometry: Dictionary = geometry_by_template.get(template_id, {})
		var geometry_ids: Dictionary = {}
		for room_variant: Variant in geometry.get("rooms", []):
			if room_variant is Dictionary:
				var geometry_room: Dictionary = room_variant
				var geometry_id: String = String(geometry_room.get("id", ""))
				if geometry_id.is_empty() or geometry_ids.has(geometry_id):
					failures.append("empty or duplicate geometry room ID in " + template_id + ": " + geometry_id)
				geometry_ids[geometry_id] = true
		var count: int = 0
		var manifest_room_ids: Dictionary = {}
		for room_variant: Variant in template_data.get("rooms", []):
			if room_variant is Dictionary:
				var room: Dictionary = room_variant
				global_rooms += 1
				var room_id: String = String(room.get("room_id", ""))
				if room_id.is_empty() or manifest_room_ids.has(room_id):
					failures.append("empty or duplicate manifest room ID in " + template_id + ": " + room_id)
				manifest_room_ids[room_id] = true
				if not geometry_ids.has(room_id):
					failures.append("room missing from geometry: " + room_id)
				var object_list: Array = room.get("objects", [])
				if int(room.get("object_count", -1)) != object_list.size():
					failures.append("room object_count mismatch: " + room_id)
				count += object_list.size()
				for item_variant: Variant in object_list:
					if not item_variant is Dictionary:
						failures.append("non-dictionary baseline instance in room: " + room_id)
						continue
					var item: Dictionary = item_variant
					var instance_id: String = String(item.get("instance_id", ""))
					if instance_id.is_empty() or instance_ids_seen.has(instance_id):
						failures.append("empty or duplicate baseline instance ID: " + instance_id)
					instance_ids_seen[instance_id] = true
					var position_value: Variant = item.get("position", null)
					if not position_value is Dictionary:
						failures.append("baseline instance missing position dictionary: " + instance_id)
					else:
						var position: Dictionary = position_value
						var px: Variant = position.get("x", null)
						var py: Variant = position.get("y", null)
						if (typeof(px) != TYPE_INT and typeof(px) != TYPE_FLOAT) or (typeof(py) != TYPE_INT and typeof(py) != TYPE_FLOAT):
							failures.append("baseline instance has non-numeric anchor: " + instance_id)
						elif not is_finite(float(px)) or not is_finite(float(py)) or float(px) < 0.0 or float(px) > 1.0 or float(py) < 0.0 or float(py) > 1.0:
							failures.append("baseline instance anchor outside normalized room bounds: " + instance_id)
					var rotation_value: Variant = item.get("rotation_deg", null)
					if typeof(rotation_value) != TYPE_INT and typeof(rotation_value) != TYPE_FLOAT:
						failures.append("baseline instance missing numeric rotation_deg: " + instance_id)
					elif not is_finite(float(rotation_value)):
						failures.append("baseline instance has non-finite rotation_deg: " + instance_id)
					var footprint_value: Variant = item.get("footprint_normalized", null)
					if not footprint_value is Dictionary:
						failures.append("baseline instance missing normalized footprint: " + instance_id)
					else:
						var footprint: Dictionary = footprint_value
						var fw: Variant = footprint.get("width", null)
						var fh: Variant = footprint.get("height", null)
						if (typeof(fw) != TYPE_INT and typeof(fw) != TYPE_FLOAT) or (typeof(fh) != TYPE_INT and typeof(fh) != TYPE_FLOAT):
							failures.append("baseline instance has non-numeric normalized footprint: " + instance_id)
						elif not is_finite(float(fw)) or not is_finite(float(fh)) or float(fw) <= 0.0 or float(fh) <= 0.0:
							failures.append("baseline instance has invalid normalized footprint: " + instance_id)
					if String(item.get("placement_class", "")).is_empty():
						failures.append("baseline instance missing placement_class: " + instance_id)
					if not objects_by_id.has(String(item.get("object_id", ""))):
						failures.append("missing catalogue object reference: " + String(item.get("object_id", "")))
		if geometry_ids.size() != manifest_room_ids.size():
			failures.append("manifest/geometry room count mismatch for " + template_id)
		global_objects += count
		var expected_count: int = [259, 274, 389][TEMPLATE_IDS.find(template_id)]
		if count != expected_count:
			failures.append("baseline instance count mismatch for %s: %d != %d" % [template_id, count, expected_count])
	if global_rooms != 110:
		failures.append("manifest rooms %d != 110" % global_rooms)
	if global_objects != 922:
		failures.append("baseline instances %d != 922" % global_objects)
	var spawn_ids_seen: Dictionary = {}
	for template_id: String in TEMPLATE_IDS:
		var spawn_records: Array = spawn_data.get("templates", {}).get(template_id, {}).get("characters", [])
		var geometry_rooms: Dictionary = {}
		for geometry_room_variant: Variant in geometry_by_template.get(template_id, {}).get("rooms", []):
			if geometry_room_variant is Dictionary:
				var geometry_room: Dictionary = geometry_room_variant
				geometry_rooms[String(geometry_room.get("id", ""))] = geometry_room
		for spawn_variant: Variant in spawn_records:
			if not spawn_variant is Dictionary:
				failures.append("non-dictionary character spawn record in " + template_id)
				continue
			var spawn: Dictionary = spawn_variant
			var character_id: String = String(spawn.get("character_id", ""))
			var spawn_room_id: String = String(spawn.get("room_id", ""))
			if character_id.is_empty() or spawn_ids_seen.has(character_id):
				failures.append("empty or duplicate character spawn ID: " + character_id)
			spawn_ids_seen[character_id] = true
			if not geometry_rooms.has(spawn_room_id):
				failures.append("character spawn references unknown room: " + spawn_room_id)
				continue
			var room_geometry: Dictionary = geometry_rooms[spawn_room_id]
			var sx: float = float(spawn.get("x", -1.0))
			var sy: float = float(spawn.get("y", -1.0))
			if sx < float(room_geometry.get("x", 0.0)) or sx > float(room_geometry.get("x", 0.0)) + float(room_geometry.get("width", 0.0)) or sy < float(room_geometry.get("y", 0.0)) or sy > float(room_geometry.get("y", 0.0)) + float(room_geometry.get("height", 0.0)):
				failures.append("character starting position is outside its authored room: " + character_id)
	if spawn_ids_seen.is_empty():
		failures.append("character starting-position file contains no characters")
	if _baseline_fingerprint() != baseline_hash or manifest != baseline_snapshot:
		failures.append("complete authored baseline fingerprint/snapshot mismatch")
	var status: String = "PASS" if failures.is_empty() else "FAIL"
	output.text = "Runtime data validation: %s\nCatalogue: %d/139 | Components: %d/40\nBaseline: %d instances / %d rooms\n%s\nFingerprint: %s" % [status, objects_by_id.size(), component_ids.size(), global_objects, global_rooms, PLACEMENT_NOTICE, baseline_hash]
	if not failures.is_empty():
		output.text += "\n\n" + "\n".join(failures)

func _on_room_selected(room_data: Dictionary) -> void:
	if room_data.is_empty():
		selected_room_data.clear()
		room_detail.text = "No room selected."
		return
	selected_room_data = room_data.duplicate(true)
	var room_id: String = String(room_data.get("id", ""))
	var room_record: Dictionary = {}
	for room_variant: Variant in manifest.get("templates", {}).get(TEMPLATE_IDS[current_template_index], {}).get("rooms", []):
		if room_variant is Dictionary and String(room_variant.get("room_id", "")) == room_id:
			room_record = room_variant
			break
	var items: Array = room_record.get("objects", [])
	var geometry: Dictionary = geometry_by_template.get(TEMPLATE_IDS[current_template_index], {})
	var geometry_room: Dictionary = {}
	for geometry_variant: Variant in geometry.get("rooms", []):
		if geometry_variant is Dictionary and String(geometry_variant.get("id", "")) == room_id:
			geometry_room = geometry_variant
			break
	var overlays: Dictionary = last_outbreak_result.get("object_overlays", {})
	var room_state: Dictionary = last_outbreak_result.get("room_states", {}).get(room_id, {})
	var lines: Array[String] = []
	lines.append("[b]%s[/b]" % String(room_data.get("name", room_id)))
	lines.append("ID: " + room_id)
	lines.append("Baseline instances: %d" % items.size())
	lines.append("Source type: " + String(room_record.get("source_room_type", "not supplied")))
	lines.append("Furnishing profile: " + String(room_record.get("furnishing_profile_id", "not supplied")))
	if last_outbreak_result.is_empty():
		lines.append("[color=#9eb4c2]Run an outbreak to see randomized object states.[/color]")
	else:
		lines.append("[b]Outbreak room event:[/b] " + String(room_state.get("event_id", "none")))
		lines.append("[b]Room effect:[/b] " + String(room_state.get("effect", "none")))
		lines.append("[b]Seed:[/b] %s" % str(last_outbreak_result.get("seed", "unknown")))
	lines.append("")
	lines.append("[b]INDIVIDUAL OBJECT INSTANCES[/b]")
	var sorted_items: Array = items.duplicate()
	sorted_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a.get("instance_id", "")) < String(b.get("instance_id", "")))
	for item_variant: Variant in sorted_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant
		var instance_id: String = String(item.get("instance_id", "unknown_instance"))
		var object_id: String = String(item.get("object_id", "unknown_object"))
		var catalogue: Dictionary = objects_by_id.get(object_id, {})
		var object_name: String = String(catalogue.get("name", object_id))
		var position: Dictionary = item.get("position", {})
		var nx: float = float(position.get("x", 0.0))
		var ny: float = float(position.get("y", 0.0))
		var map_x: float = float(geometry_room.get("x", 0.0)) + nx * float(geometry_room.get("width", 0.0))
		var map_y: float = float(geometry_room.get("y", 0.0)) + ny * float(geometry_room.get("height", 0.0))
		if item.get("world_position", null) is Dictionary:
			var world_position: Dictionary = item.get("world_position", {})
			map_x = float(world_position.get("x", 0.0))
			map_y = float(world_position.get("y", 0.0))
		var overlay: Dictionary = overlays.get(instance_id, {})
		var state_text: String = "UNCHANGED — baseline"
		if not overlay.is_empty():
			state_text = "CHANGED — " + String(overlay.get("state", "unspecified"))
		lines.append("")
		lines.append("[b]%s[/b] ×%s" % [object_name, str(item.get("quantity_index", "?"))])
		lines.append("Instance: " + instance_id)
		lines.append("Object ID: " + object_id)
		lines.append("State: " + state_text)
		if not overlay.is_empty():
			lines.append("Event: " + String(overlay.get("event_id", "unknown")))
		lines.append("Room position (normalized): x=%.4f, y=%.4f" % [nx, ny])
		lines.append("Map position (abstract units): x=%.3f, y=%.3f" % [map_x, map_y])
		lines.append("Rotation: %s°" % str(item.get("rotation_deg", 0)))
		lines.append("Placement: " + String(item.get("placement_class", "interior")))
		var footprint: Dictionary = item.get("footprint_normalized", {})
		if not footprint.is_empty():
			lines.append("Footprint (normalized): %.4f × %.4f" % [float(footprint.get("width", 0.0)), float(footprint.get("height", 0.0))])
	room_detail.text = "\n".join(lines)

func _on_view_option_changed(_pressed: bool) -> void:
	map_view.display_image = image_toggle.button_pressed
	map_view.show_footprints = footprint_toggle.button_pressed
	map_view.show_room_labels = labels_toggle.button_pressed
	map_view.queue_redraw()

func _on_template_selected(index: int) -> void:
	_load_template(index)
	_run_internal_validation()

func _baseline_fingerprint() -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(manifest).to_utf8_buffer())
	return context.finish().hex_encode()

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		data_load_errors.append("Missing required data file: " + path)
		return {}
	var text_data: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text_data)
	if not parsed is Dictionary:
		data_load_errors.append("Invalid JSON object: " + path)
		return {}
	return parsed
