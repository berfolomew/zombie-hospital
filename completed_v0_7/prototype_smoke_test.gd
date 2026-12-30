extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func _run() -> void:
	var packed: PackedScene = load("res://completed_v0_7/prototype.tscn") as PackedScene
	_check(packed != null, "Prototype scene failed to load.")
	if packed == null:
		quit(1)
		return
	var app: Variant = packed.instantiate()
	_check(app != null, "Prototype scene did not instantiate.")
	if app == null:
		quit(1)
		return
	root.add_child(app)
	await process_frame
	_check(app.map_view != null, "Map view was not created.")
	_check(app.output != null, "Output panel was not created.")
	_check(app.template_select != null, "Template selection control is missing.")
	_check(app.room_detail != null, "Room inspector is missing.")
	app._update_responsive_layout(540.0)
	_check(app.content_split.vertical, "Narrow viewport did not switch to vertical layout.")
	app._update_responsive_layout(1280.0)
	_check(not app.content_split.vertical, "Wide viewport did not switch to horizontal layout.")
	app._run_internal_validation()
	_check(app.output.text.contains("PASS"), "Internal data validation did not pass: " + app.output.text)
	_check(app.output.text.contains("Every catalogue object"), "Map-wide placement policy is not visible in validation.")
	var expected_rooms: Array[int] = [37, 44, 29]
	var expected_items: Array[int] = [288, 282, 397]
	var expected_room_items: Array[int] = [259, 274, 389]
	var expected_corridor_items: Array[int] = [29, 8, 8]
	var expected_image_sizes: Array[Vector2] = [Vector2(1536.0, 1256.0), Vector2(1536.0, 1006.0), Vector2(1536.0, 895.0)]
	for index: int in range(3):
		app._load_template(index)
		await process_frame
		_check(app.map_view.rooms.size() == expected_rooms[index], "Template %d room count mismatch." % index)
		_check(app.map_view.furnishings.size() == expected_items[index], "Template %d room-plus-corridor object count mismatch." % index)
		var floor_template: Dictionary = app.manifest.get("templates", {}).get(app.TEMPLATE_IDS[index], {})
		var room_object_count: int = 0
		for room_variant: Variant in floor_template.get("rooms", []):
			if room_variant is Dictionary:
				room_object_count += (room_variant as Dictionary).get("objects", []).size()
		_check(room_object_count == expected_room_items[index], "Template %d room-only object count mismatch." % index)
		_check(floor_template.get("corridor_furnishings", []).size() == expected_corridor_items[index], "Template %d corridor object count mismatch." % index)
		_check(not app.map_view.corridors.is_empty(), "Template %d has no circulation corridors." % index)
		_check(not app.map_view.doors.is_empty(), "Template %d has no rendered doorway records." % index)
		_check(app.map_view.source_texture != null, "Template %d source plan did not load." % index)
		if app.map_view.source_texture != null:
			_check(app.map_view.source_texture.get_size() == expected_image_sizes[index], "Template %d source plan dimensions mismatch." % index)
		if not app.map_view.rooms.is_empty():
			var first_room: Dictionary = app.map_view.rooms[0]
			var center := Vector2(float(first_room.get("x", 0.0)) + float(first_room.get("width", 0.0)) * 0.5, float(first_room.get("y", 0.0)) + float(first_room.get("height", 0.0)) * 0.5)
			app.map_view._select_room_at(app.map_view._world_point(center.x, center.y))
			_check(app.map_view.selected_room_id == String(first_room.get("id", "")), "Template %d room selection failed." % index)
			_check(app.room_detail.text.contains(String(first_room.get("id", ""))), "Template %d room inspector did not update." % index)
		app.map_view.zoom_by(1.5, app.map_view.size * 0.5)
		_check(app.map_view.zoom_factor > 1.0, "Template %d zoom control failed." % index)
		app.map_view.fit_view()
		_check(is_equal_approx(app.map_view.zoom_factor, 1.0), "Template %d fit-view reset failed." % index)
		_check(app.manifest == app.baseline_snapshot, "Authored manifest changed during template %d test." % index)
	app._load_template(0)
	app._export_result()
	var stem: String = "user://prototype_exports/map_001_clinical_diagnostic_floor_authored_baseline"
	var result_path: String = stem + ".json"
	var report_path: String = stem + "_report.json"
	_check(FileAccess.file_exists(result_path), "Authored baseline export file was not created.")
	_check(FileAccess.file_exists(report_path), "Authored baseline report was not created.")
	if FileAccess.file_exists(result_path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(result_path))
		_check(data is Dictionary, "Authored baseline export is not valid JSON.")
		if data is Dictionary:
			_check(data.get("existing_object_instances", []).size() == 288, "Authored baseline export count mismatch.")
			_check(String(data.get("mode", "")) == "authored_baseline", "Export mode is not authored baseline.")
	app.queue_free()
	await process_frame
	if failures.is_empty():
		print("PROTOTYPE SMOKE TEST: PASS")
		quit(0)
	else:
		print("PROTOTYPE SMOKE TEST: FAIL (%d issues)" % failures.size())
		quit(1)
