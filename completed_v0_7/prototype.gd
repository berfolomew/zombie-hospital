extends Control

const TEMPLATE_IDS: Array[String] = ["map_001_clinical_diagnostic_floor", "map_002_outpatient_clinic_floor", "map_003_inpatient_rehabilitation_floor"]
const TEMPLATE_LABELS: Array[String] = ["Clinical / Diagnostic — 37 rooms", "Outpatient Clinic — 44 rooms", "Inpatient Rehabilitation — 29 rooms"]
const GEOMETRY_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_geometry.json", "map_002_outpatient_clinic_floor_geometry.json", "map_003_inpatient_rehabilitation_floor_geometry.json"]
const IMAGE_FILES: Array[String] = ["map_001_clinical_diagnostic_floor_source.webp", "map_002_outpatient_clinic_floor_source.webp", "map_003_inpatient_rehabilitation_floor_source.webp"]
const PACKAGE: String = "res://completed_v0_7/"
const PROVISIONAL_NOTICE: String = "GENERATION BLOCKED — owner-approved eligibility, population and placement rules are missing. Canonical profile nulls are unchanged. Geometry is abstract and cannot certify collision-safe placement."

var objects_by_id: Dictionary = {}
var geometry_by_template: Dictionary = {}
var manifest: Dictionary = {}
var profile_by_id: Dictionary = {}
var generated_additions: Array = []
var current_template_index: int = 0
var is_generated_view: bool = false
var baseline_hash: String = ""
var baseline_snapshot: Dictionary = {}
var data_load_errors: Array[String] = []
var output: RichTextLabel
var map_view: HospitalMapView
var template_select: OptionButton
var seed_edit: LineEdit
var mode_label: Label
var warning_label: Label
var room_detail: RichTextLabel
var image_toggle: CheckButton
var footprint_toggle: CheckButton
var labels_toggle: CheckButton
var content_split: SplitContainer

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
	subtitle.text = "Authored baseline inspection • deterministic export shell • procedural stages safely gated"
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
	seed_edit = LineEdit.new()
	seed_edit.placeholder_text = "Integer seed"
	seed_edit.text = "314159"
	seed_edit.custom_minimum_size.x = 125.0
	controls.add_child(seed_edit)
	var baseline_button := Button.new()
	baseline_button.text = "Show baseline"
	baseline_button.pressed.connect(_show_baseline)
	controls.add_child(baseline_button)
	var generation_button := Button.new()
	generation_button.text = "Check generation"
	generation_button.tooltip_text = "Checks the seed and reports which procedural stages are blocked. Does not invent objects."
	generation_button.pressed.connect(_generate)
	controls.add_child(generation_button)
	var export_button := Button.new()
	export_button.text = "Export JSON + report"
	export_button.pressed.connect(_export_result)
	controls.add_child(export_button)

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
	warning_label.text = PROVISIONAL_NOTICE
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
	profile_by_id.clear()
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
	var profiles: Dictionary = _read_json(PACKAGE + "object_generation_profiles.json")
	for profile_variant: Variant in profiles.get("profiles", []):
		if profile_variant is Dictionary:
			var profile: Dictionary = profile_variant
			var profile_id: String = String(profile.get("object_id", ""))
			if profile_id.is_empty() or profile_by_id.has(profile_id):
				data_load_errors.append("Invalid or duplicate generation profile ID: " + profile_id)
			else:
				profile_by_id[profile_id] = profile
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
	generated_additions.clear()
	is_generated_view = false
	map_view.configure(geometry, template_data, texture, image_toggle.button_pressed)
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

func _generate() -> void:
	var seed_text: String = seed_edit.text.strip_edges()
	if not seed_text.is_valid_int():
		output.text = "ERROR: Seed must be a signed integer."
		return
	if manifest != baseline_snapshot or _baseline_fingerprint() != baseline_hash:
		output.text = "ERROR: authored baseline changed in memory. Generation cancelled."
		return
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	generated_additions.clear()
	map_view.furnishings = _items_for_template(template_data)
	map_view.queue_redraw()
	is_generated_view = true
	mode_label.text = "GENERATION BLOCKED — BASELINE ONLY\n%s\nBaseline: %d  |  additions: 0\nSeed: %d" % [String(template_data.get("title", template_id)), map_view.furnishings.size(), seed_text.to_int()]
	output.text = "Seed accepted: %d\nNo additions generated. Canonical eligibility, population, placement, condition and relocation parameters remain unresolved. The authored baseline is displayed unchanged.\n\n%s" % [seed_text.to_int(), PROVISIONAL_NOTICE]

func _show_baseline() -> void:
	_load_template(current_template_index)
	_run_internal_validation()

func _export_result() -> void:
	var seed_text: String = seed_edit.text.strip_edges()
	if not seed_text.is_valid_int():
		output.text = "ERROR: enter an integer seed before export."
		return
	if manifest != baseline_snapshot or _baseline_fingerprint() != baseline_hash:
		output.text = "ERROR: baseline integrity check failed; export cancelled."
		return
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var template_data: Dictionary = manifest.get("templates", {}).get(template_id, {})
	var baseline: Array = _items_for_template(template_data)
	var report: Dictionary = _report_for_export(template_data, seed_text.to_int())
	var contents: Dictionary = {"schema": "prototype_export_v1", "template_id": template_id, "seed": seed_text.to_int(), "mode": "generation_blocked_baseline" if is_generated_view else "authored_baseline", "geometry_units": String(geometry_by_template[template_id].get("units", "unknown")), "baseline_fingerprint": baseline_hash, "baseline_instances": baseline, "generated_additions": generated_additions.duplicate(true), "report": report}
	var base: String = "user://prototype_exports"
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		output.text = "ERROR: could not create export directory (code %d)." % directory_error
		return
	var stem: String = "%s_seed_%d" % [template_id, seed_text.to_int()]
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
		output.text = "PARTIAL EXPORT: result JSON saved, but report file could not be opened. Error code: %d" % FileAccess.get_open_error()
		return
	report_file.store_string(JSON.stringify(report, "\t"))
	report_file.flush()
	report_file.close()
	output.text = "EXPORT COMPLETE\n%s\n%s\n\nBaseline fingerprint: %s\nMode: %s" % [json_path, report_path, baseline_hash, String(report.get("status", "unknown"))]

func _report_for_export(template_data: Dictionary, seed_value: int) -> Dictionary:
	var template_id: String = TEMPLATE_IDS[current_template_index]
	var geometry: Dictionary = geometry_by_template[template_id]
	return {"status": "generation_blocked_baseline_only" if is_generated_view else "baseline_only", "template_id": template_id, "seed": seed_value, "rooms": int(template_data.get("room_count", 0)), "baseline_instances": _items_for_template(template_data).size(), "generated_additions": generated_additions.size(), "generation_note": "No procedural additions are emitted because owner-approved eligibility, population and placement parameters are absent.", "blocked_stages": ["eligibility and population weights are unresolved in canonical profiles", "condition distributions and room/event modifiers are unapproved", "placement zones and collision policies are incomplete", "relocation probabilities and destinations are unapproved", "geometry is abstract and cannot certify collision-safe placement"], "geometry_units": String(geometry.get("units", "unknown")), "baseline_fingerprint": baseline_hash, "room_type_mapping": "unclassified source room types are preserved; no inferred room eligibility used"}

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
	if objects_by_id.size() != 130:
		failures.append("catalogue size %d != 130" % objects_by_id.size())
	if profile_by_id.size() != objects_by_id.size():
		failures.append("generation profile/catalogue ID count mismatch")
	for profile_id_variant: Variant in profile_by_id.keys():
		if not objects_by_id.has(String(profile_id_variant)):
			failures.append("extra profile without catalogue object: " + String(profile_id_variant))
	for object_id_variant: Variant in objects_by_id.keys():
		if not profile_by_id.has(String(object_id_variant)):
			failures.append("missing profile for catalogue object: " + String(object_id_variant))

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
		var expected_count: int = [254, 274, 299][TEMPLATE_IDS.find(template_id)]
		if count != expected_count:
			failures.append("baseline instance count mismatch for %s: %d != %d" % [template_id, count, expected_count])
	if global_rooms != 110:
		failures.append("manifest rooms %d != 110" % global_rooms)
	if global_objects != 827:
		failures.append("baseline instances %d != 827" % global_objects)
	if _baseline_fingerprint() != baseline_hash or manifest != baseline_snapshot:
		failures.append("complete authored baseline fingerprint/snapshot mismatch")
	var status: String = "PASS" if failures.is_empty() else "FAIL"
	output.text = "Runtime data validation: %s\nCatalogue: %d/130 | Profiles: %d/130 | Components: %d/40\nBaseline: %d instances / %d rooms\nFingerprint: %s" % [status, objects_by_id.size(), profile_by_id.size(), component_ids.size(), global_objects, global_rooms, baseline_hash]
	if not failures.is_empty():
		output.text += "\n\n" + "\n".join(failures)

func _on_room_selected(room_data: Dictionary) -> void:
	if room_data.is_empty():
		room_detail.text = "No room selected."
		return
	var room_id: String = String(room_data.get("id", ""))
	var room_record: Dictionary = {}
	for room_variant: Variant in manifest.get("templates", {}).get(TEMPLATE_IDS[current_template_index], {}).get("rooms", []):
		if room_variant is Dictionary and String(room_variant.get("room_id", "")) == room_id:
			room_record = room_variant
			break
	var counts: Dictionary = {}
	for item_variant: Variant in room_record.get("objects", []):
		if item_variant is Dictionary:
			var object_id: String = String(item_variant.get("object_id", ""))
			var object_name: String = String(objects_by_id.get(object_id, {}).get("name", object_id))
			counts[object_name] = int(counts.get(object_name, 0)) + 1
	var lines: Array[String] = []
	lines.append("[b]%s[/b]" % String(room_data.get("name", room_id)))
	lines.append("ID: " + room_id)
	lines.append("Baseline instances: %d" % room_record.get("objects", []).size())
	lines.append("Source type: " + String(room_record.get("source_room_type", "not supplied")))
	lines.append("Furnishing profile: " + String(room_record.get("furnishing_profile_id", "not supplied")))
	lines.append("")
	var names: Array = counts.keys()
	names.sort()
	for object_name: String in names:
		lines.append("%s × %d" % [object_name, counts[object_name]])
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
