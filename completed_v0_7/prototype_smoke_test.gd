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
	_check(app != null, "Prototype scene did not instantiate a Control.")
	if app == null:
		quit(1)
		return
	root.add_child(app)
	await process_frame
	_check(app.map_view != null, "Map view was not created.")
	_check(app.output != null, "Output panel was not created.")
	app._update_responsive_layout(540.0)
	_check(app.content_split.vertical, "Narrow viewport did not switch to vertical layout.")
	app._update_responsive_layout(1280.0)
	_check(not app.content_split.vertical, "Wide viewport did not switch to horizontal layout.")
	app._run_internal_validation()
	_check(app.output.text.contains("PASS"), "Internal data validation did not pass: " + app.output.text)

	var expected_rooms: Array[int] = [37, 44, 29]
	var expected_items: Array[int] = [214, 274, 299]
	var expected_image_sizes: Array[Vector2] = [Vector2(1536.0, 1256.0), Vector2(1536.0, 1006.0), Vector2(1536.0, 895.0)]
	for index: int in range(3):
		app._load_template(index)
		await process_frame
		_check(app.map_view.rooms.size() == expected_rooms[index], "Template %d room count mismatch." % index)
		_check(app.map_view.furnishings.size() == expected_items[index], "Template %d baseline instance count mismatch." % index)
		_check(not app.map_view.corridors.is_empty(), "Template %d has no circulation corridors." % index)
		_check(not app.map_view.doors.is_empty(), "Template %d has no rendered doorway records." % index)
		if index == 1:
			for room_variant: Variant in app.map_view.rooms:
				if room_variant is Dictionary:
					var room: Dictionary = room_variant
					_check(float(room.get("width", 0.0)) > 1.0, "Outpatient room has collapsed width: " + String(room.get("name", "")))
					_check(float(room.get("width", 0.0)) < 20.0, "Outpatient room spans multiple rooms: " + String(room.get("name", "")))
		if index == 2:
			_check(app.map_view._geometry_room("two_patient_room_ne2_9").is_empty(), "Removed top-right rehabilitation room is still present.")
		_check(app.map_view.source_texture != null, "Template %d source plan did not load." % index)
		if app.map_view.source_texture != null:
			_check(app.map_view.source_texture.get_size() == expected_image_sizes[index], "Template %d source plan dimensions mismatch." % index)
		if not app.map_view.rooms.is_empty():
			var first_room: Dictionary = app.map_view.rooms[0]
			var room_center := Vector2(float(first_room.get("x", 0.0)) + float(first_room.get("width", 0.0)) * 0.5, float(first_room.get("y", 0.0)) + float(first_room.get("height", 0.0)) * 0.5)
			app.map_view._select_room_at(app.map_view._world_point(room_center.x, room_center.y))
			_check(app.map_view.selected_room_id == String(first_room.get("id", "")), "Template %d room selection failed." % index)
			_check(app.room_detail.text.contains(String(first_room.get("id", ""))), "Template %d room inspector did not update." % index)
		app.map_view.zoom_by(1.5, app.map_view.size * 0.5)
		_check(app.map_view.zoom_factor > 1.0, "Template %d zoom control failed." % index)
		app.map_view.fit_view()
		_check(is_equal_approx(app.map_view.zoom_factor, 1.0), "Template %d fit-view reset failed." % index)
		app.seed_edit.text = "8675309"
		app._generate()
		_check(app.generated_additions.is_empty(), "Blocked generation unexpectedly emitted additions.")
		_check(app.map_view.furnishings.size() == expected_items[index], "Blocked generation changed baseline instance count.")
		var first_output: String = JSON.stringify(app.map_view.furnishings)
		app._generate()
		var second_output: String = JSON.stringify(app.map_view.furnishings)
		_check(first_output == second_output, "Repeated blocked-seed output differs for template %d." % index)
		_check(app.manifest == app.baseline_snapshot, "Authored manifest changed during template %d test." % index)

	app._load_template(0)
	app.seed_edit.text = "8675309"
	app._generate()
	app._export_result()
	var export_base: String = "user://prototype_exports/map_001_clinical_diagnostic_floor_seed_8675309"
	var result_path: String = export_base + ".json"
	var report_path: String = export_base + "_report.json"
	_check(FileAccess.file_exists(result_path), "Result export file was not created.")
	_check(FileAccess.file_exists(report_path), "Report export file was not created.")
	if FileAccess.file_exists(result_path):
		var result_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(result_path))
		_check(result_data is Dictionary, "Result export is not valid JSON object data.")
		if result_data is Dictionary:
			_check(result_data.get("baseline_instances", []).size() == 214, "Result export baseline count mismatch.")
			_check(result_data.get("generated_additions", []).is_empty(), "Result export contains unsupported additions.")
	if FileAccess.file_exists(report_path):
		var report_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(report_path))
		_check(report_data is Dictionary, "Report export is not valid JSON object data.")
		if report_data is Dictionary:
			_check(String(report_data.get("status", "")).contains("blocked"), "Export report does not state blocked generation.")

	app.queue_free()
	await process_frame
	if failures.is_empty():
		print("PROTOTYPE SMOKE TEST: PASS")
		quit(0)
	else:
		print("PROTOTYPE SMOKE TEST: FAIL (%d issues)" % failures.size())
		quit(1)
