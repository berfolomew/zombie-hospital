extends Node3D

const PACKAGE := "res://completed_v0_7/"
const FLOOR_IDS := ["map_001_clinical_diagnostic_floor", "map_002_outpatient_clinic_floor", "map_003_inpatient_rehabilitation_floor"]
const FLOOR_LABELS := ["Clinical / Diagnostic", "Outpatient Clinic", "Inpatient / Rehabilitation"]
var active_floor_id := FLOOR_IDS[0]
const MANIFEST_PATH := PACKAGE + "room_furnishing_manifest.json"
const OBJECTS_PATH := PACKAGE + "objects.json"
const WALL_HEIGHT := 3.2
const WALL_THICKNESS_FALLBACK := 0.18
const PLAYER_HEIGHT := 1.65
const MOVE_SPEED := 4.0
const LOOK_SENSITIVITY := 0.0025
const TACTICAL_MOVE_RANGE := 6.0

var player: CharacterBody3D
var camera: Camera3D
var status_label: Label
var touch_move := Vector2.ZERO
var look_touch_active := false
var last_look_position := Vector2.ZERO
var active_touches: Dictionary = {}
var pinch_start_distance := 0.0
var pinch_start_zoom := 4.8
var camera_zoom_distance := 4.8
var mouse_look_active := false
var yaw := 0.0
var pitch := deg_to_rad(-13.0)
var movement_remaining := TACTICAL_MOVE_RANGE
var move_target := Vector3.ZERO
var moving_to_target := false
var movement_ring: MeshInstance3D
var arrange_mode := false
var selected_object: Node3D
var dragging_object := false
var object_nodes: Array[Node3D] = []
var room_records: Array = []
var room_label: Label
var selected_label: Label
var arrange_button: Button
var floor_bounds := Rect2(0, 0, 96, 65.37)

# CC0 hospital prop models. The former stainless instrument trolley source is
# intentionally excluded; no trolley GLB is requested or cached.
const EXTERNAL_ASSETS := [
	{"id":"bed", "url":"https://mint.gg/free-3d-models/download/adjustable-hospital-bed.glb", "cache":"bed.glb", "fit":Vector3(0.95, 1.05, 1.9)},
	{"id":"gurney", "url":"https://mint.gg/free-3d-models/download/hospital-gurney-stretcher.glb", "cache":"gurney.glb", "fit":Vector3(1.0, 1.15, 1.9)},
	{"id":"wheelchair", "url":"https://mint.gg/free-3d-models/download/folding-wheelchair.glb", "cache":"wheelchair.glb", "fit":Vector3(0.85, 1.1, 0.95)},
	{"id":"cabinet", "url":"https://mint.gg/free-3d-models/download/hospital-bedside-cabinet.glb", "cache":"cabinet.glb", "fit":Vector3(0.85, 1.35, 0.75)},
	{"id":"monitor", "url":"https://mint.gg/free-3d-models/download/hospital-patient-monitor.glb", "cache":"monitor.glb", "fit":Vector3(0.85, 1.35, 0.75)},
	{"id":"crash_cart", "url":"https://mint.gg/free-3d-models/download/medical-crash-cart.glb", "cache":"crash_cart.glb", "fit":Vector3(0.95, 1.45, 0.85)},
	{"id":"chair", "url":"https://mint.gg/free-3d-models/download/hospital-waiting-room-chairs.glb", "cache":"chair.glb", "fit":Vector3(1.25, 1.1, 0.75)},
	{"id":"exam_table", "url":"https://mint.gg/free-3d-models/download/hospital-exam-table.glb", "cache":"exam_table.glb", "fit":Vector3(1.0, 1.2, 1.9)},
	{"id":"privacy_screen", "url":"https://mint.gg/free-3d-models/download/hospital-privacy-screen.glb", "cache":"privacy_screen.glb", "fit":Vector3(1.55, 1.85, 0.75)},
	{"id":"waste_bin", "url":"https://mint.gg/free-3d-models/download/biohazard-waste-bag-bin.glb", "cache":"waste_bin.glb", "fit":Vector3(0.55, 0.95, 0.55)},
	{"id":"ct_scanner", "url":"https://mint.gg/free-3d-models/download/ct-scanner-machine.glb", "cache":"ct_scanner.glb", "fit":Vector3(2.0, 2.0, 2.0)},
	{"id":"ecg", "url":"https://mint.gg/free-3d-models/download/ecg-machine.glb", "cache":"ecg.glb", "fit":Vector3(0.8, 1.4, 0.8)},
	{"id":"ultrasound", "url":"https://mint.gg/free-3d-models/download/ultrasound-machine.glb", "cache":"ultrasound.glb", "fit":Vector3(0.9, 1.5, 0.9)},
	{"id":"mammography", "url":"https://mint.gg/free-3d-models/download/mammography-machine.glb", "cache":"mammography.glb", "fit":Vector3(1.0, 1.9, 1.2)},
	{"id":"anesthesia", "url":"https://mint.gg/free-3d-models/download/anesthesia-machine.glb", "cache":"anesthesia.glb", "fit":Vector3(0.9, 1.5, 0.9)},
	{"id":"oxygen", "url":"https://mint.gg/free-3d-models/download/medical-oxygen-cylinder.glb", "cache":"oxygen.glb", "fit":Vector3(0.7, 1.8, 0.75)},
	{"id":"fire_extinguisher", "url":"https://mint.gg/free-3d-models/download/fire-extinguisher.glb", "cache":"fire_extinguisher.glb", "fit":Vector3(0.45, 1.0, 0.45)},
	{"id":"table", "url":"https://mint.gg/free-3d-models/download/oak-dining-table.glb", "cache":"table.glb", "fit":Vector3(1.6, 0.9, 1.1)},
	{"id":"bookshelf", "url":"https://mint.gg/free-3d-models/download/wooden-bookshelf.glb", "cache":"bookshelf.glb", "fit":Vector3(0.9, 1.8, 0.45)},
	{"id":"sink", "url":"https://mint.gg/free-3d-models/download/pedestal-bathroom-sink.glb", "cache":"sink.glb", "fit":Vector3(0.9, 1.0, 0.8)},
	{"id":"toilet", "url":"https://mint.gg/free-3d-models/download/white-porcelain-toilet.glb", "cache":"toilet.glb", "fit":Vector3(0.9, 1.0, 1.0)},
	{"id":"refrigerator", "url":"https://mint.gg/free-3d-models/download/white-top-freezer-refrigerator.glb", "cache":"refrigerator.glb", "fit":Vector3(0.85, 1.9, 0.9)},
	{"id":"surgical_light", "url":"https://mint.gg/free-3d-models/download/surgical-operating-light.glb", "cache":"surgical_light.glb", "fit":Vector3(1.0, 1.25, 1.0)},
	{"id":"sanitizer", "url":"https://mint.gg/free-3d-models/download/hand-sanitizer-dispenser-stand.glb", "cache":"sanitizer.glb", "fit":Vector3(0.55, 1.9, 0.6)},
	{"id":"washer", "url":"https://mint.gg/free-3d-models/download/front-load-washing-machine.glb", "cache":"washer.glb", "fit":Vector3(1.0, 1.9, 1.0)},
	{"id":"dryer", "url":"https://mint.gg/free-3d-models/download/clothes-dryer.glb", "cache":"dryer.glb", "fit":Vector3(0.85, 1.0, 0.85)},
	{"id":"dishwasher", "url":"https://mint.gg/free-3d-models/download/built-in-dishwasher.glb", "cache":"dishwasher.glb", "fit":Vector3(1.0, 1.9, 1.0)},
	{"id":"oven", "url":"https://mint.gg/free-3d-models/download/built-in-wall-oven.glb", "cache":"oven.glb", "fit":Vector3(1.0, 1.9, 1.0)},
	{"id":"range", "url":"https://mint.gg/free-3d-models/download/kitchen-gas-stove.glb", "cache":"range.glb", "fit":Vector3(1.0, 1.9, 1.0)},
	{"id":"whiteboard", "url":"https://mint.gg/free-3d-models/download/wall-mounted-whiteboard.glb", "cache":"whiteboard.glb", "fit":Vector3(1.9, 1.45, 0.3)}
]
var asset_targets: Dictionary = {}
var asset_load_status: Dictionary = {}
var asset_loading_started := false

func _ready() -> void:
	if get_tree().root.has_meta("zombie_hospital_active_floor"):
		active_floor_id = String(get_tree().root.get_meta("zombie_hospital_active_floor"))
	_configure_input()
	_load_and_build_world()
	_build_player()
	_build_interface()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Keep stable procedural models active; avoid network asset downloads.

func _configure_input() -> void:
	_add_key_action("move_forward", [KEY_W, KEY_UP])
	_add_key_action("move_back", [KEY_S, KEY_DOWN])
	_add_key_action("move_left", [KEY_A, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])

func _add_key_action(action_name: String, key_codes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key_code in key_codes:
		var key_event := InputEventKey.new()
		key_event.physical_keycode = int(key_code)
		InputMap.action_add_event(action_name, key_event)

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Missing world data: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_error("Invalid JSON world data: " + path)
	return {}

func _load_and_build_world() -> void:
	var geometry := _load_json(PACKAGE + active_floor_id + "_geometry.json")
	var manifest := _load_json(MANIFEST_PATH)
	var catalogue := _load_json(OBJECTS_PATH)
	if geometry.is_empty() or manifest.is_empty() or catalogue.is_empty():
		return
	room_records = geometry.get("rooms", [])
	var bounds: Dictionary = geometry.get("map_bounds", {})
	floor_bounds = Rect2(float(bounds.get("x", 0.0)), float(bounds.get("y", 0.0)), float(bounds.get("width", 96.0)), float(bounds.get("height", 65.37)))
	_build_floor()
	_build_walls(geometry.get("walls", []))
	_build_doors(geometry.get("doors", []), geometry.get("walls", []))
	_build_ceiling_fixtures(geometry.get("rooms", []))
	_build_room_lighting(geometry.get("rooms", []))
	var template: Dictionary = manifest.get("templates", {}).get(active_floor_id, {})
	var room_by_id: Dictionary = {}
	for room_variant in geometry.get("rooms", []):
		if room_variant is Dictionary:
			room_by_id[String(room_variant.get("id", ""))] = room_variant
	for room_variant in template.get("rooms", []):
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var room_id := String(room.get("room_id", ""))
		var room_geometry: Dictionary = room_by_id.get(room_id, {})
		for item_variant in room.get("objects", []):
			if item_variant is Dictionary:
				_build_furnishing(item_variant, room_geometry, catalogue.get("objects", []))
	# Corridor fixtures are world-positioned in the authored manifest.
	for item_variant in template.get("corridor_furnishings", []):
		if item_variant is Dictionary:
			_build_furnishing(item_variant, {}, catalogue.get("objects", []))
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.74)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.0
	add_child(sun)

func _material(color: Color, roughness := 0.88) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _static_box(parent: Node3D, position: Vector3, size: Vector3, color: Color, collision := true) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(color)
	instance.position = position
	parent.add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		parent.add_child(body)
	return instance

func _build_floor() -> void:
	var floor := _static_box(self, Vector3(floor_bounds.position.x + floor_bounds.size.x * 0.5, -0.12, floor_bounds.position.y + floor_bounds.size.y * 0.5), Vector3(floor_bounds.size.x, 0.24, floor_bounds.size.y), Color("#aeb4b5"))
	floor.name = "AuthoredFloorSlab"
	# Subtle floor tile grid, scaled to the authored coordinate system.
	var grid_mat := _material(Color("#929b9e"))
	for x in range(int(floor_bounds.position.x), int(floor_bounds.end.x) + 1, 2):
		var line := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.012, 0.006, floor_bounds.size.y)
		line.mesh = mesh
		line.material_override = grid_mat
		line.position = Vector3(float(x), 0.006, floor_bounds.position.y + floor_bounds.size.y * 0.5)
		add_child(line)
	for z in range(int(floor_bounds.position.y), int(floor_bounds.end.y) + 1, 2):
		var line := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(floor_bounds.size.x, 0.006, 0.012)
		line.mesh = mesh
		line.material_override = grid_mat
		line.position = Vector3(floor_bounds.position.x + floor_bounds.size.x * 0.5, 0.006, float(z))
		add_child(line)

func _build_walls(wall_records: Array) -> void:
	for record_variant in wall_records:
		if not record_variant is Dictionary:
			continue
		var wall: Dictionary = record_variant
		var a := Vector2(float(wall.get("x1", 0.0)), float(wall.get("y1", 0.0)))
		var b := Vector2(float(wall.get("x2", 0.0)), float(wall.get("y2", 0.0)))
		var delta := b - a
		var length := delta.length()
		if length <= 0.01:
			continue
		var thickness := maxf(float(wall.get("thickness", WALL_THICKNESS_FALLBACK)), 0.12)
		var horizontal := absf(delta.x) >= absf(delta.y)
		var start_value := minf(a.x, b.x) if horizontal else minf(a.y, b.y)
		var end_value := maxf(a.x, b.x) if horizontal else maxf(a.y, b.y)
		var fixed_value := a.y if horizontal else a.x
		var openings: Array = wall.get("openings", [])
		var ranges: Array[Vector2] = []
		for opening_variant in openings:
			if opening_variant is Dictionary:
				var opening: Dictionary = opening_variant
				var center_value := float(opening.get("center", (start_value + end_value) * 0.5))
				var half_width := maxf(float(opening.get("width", 0.0)) * 0.5, 0.0)
				ranges.append(Vector2(clampf(center_value-half_width, start_value, end_value), clampf(center_value+half_width, start_value, end_value)))
		ranges.sort_custom(func(left: Vector2, right: Vector2) -> bool: return left.x < right.x)
		var cursor := start_value
		var segment_index := 0
		for opening_range in ranges:
			if opening_range.x > cursor:
				_add_wall_segment(horizontal, fixed_value, cursor, opening_range.x, thickness, String(wall.get("id", "Wall")) + "_" + str(segment_index))
				segment_index += 1
			cursor = maxf(cursor, opening_range.y)
		if cursor < end_value:
			_add_wall_segment(horizontal, fixed_value, cursor, end_value, thickness, String(wall.get("id", "Wall")) + "_" + str(segment_index))

func _add_wall_segment(horizontal: bool, fixed_value: float, start_value: float, end_value: float, thickness: float, segment_name: String) -> void:
	var length := end_value - start_value
	if length <= 0.01:
		return
	var center := (start_value + end_value) * 0.5
	var position := Vector3(center, WALL_HEIGHT * 0.5, fixed_value) if horizontal else Vector3(fixed_value, WALL_HEIGHT * 0.5, center)
	var size := Vector3(length, WALL_HEIGHT, thickness) if horizontal else Vector3(thickness, WALL_HEIGHT, length)
	var wall_node := _static_box(self, position, size, Color("#d9d6ce"))
	wall_node.name = segment_name
	# Continuous hospital-grade lower wall protection and a narrow mid-wall
	# service rail make the otherwise flat architectural shell read as an
	# interior without changing any authored wall or doorway geometry.
	var trim_height := 0.16
	var trim_y := trim_height * 0.5 + 0.025
	var trim_pos := Vector3(center, trim_y, fixed_value) if horizontal else Vector3(fixed_value, trim_y, center)
	var trim_size := Vector3(length, trim_height, thickness + 0.035) if horizontal else Vector3(thickness + 0.035, trim_height, length)
	_static_box(self, trim_pos, trim_size, Color("#87979b"), false)
	var rail_y := 0.92
	var rail_pos := Vector3(center, rail_y, fixed_value) if horizontal else Vector3(fixed_value, rail_y, center)
	var rail_size := Vector3(length, 0.045, thickness + 0.055) if horizontal else Vector3(thickness + 0.055, 0.045, length)
	_static_box(self, rail_pos, rail_size, Color("#a9b6b8"), false)

func _build_ceiling_fixtures(room_records: Array) -> void:
	# A restrained, emissive ceiling panel per authored room adds visual
	# orientation and hospital lighting cues without altering floorplan data.
	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color("#e4edf0")
	panel_material.emission_enabled = true
	panel_material.emission = Color("#c8e4ef")
	panel_material.emission_energy_multiplier = 0.7
	panel_material.roughness = 0.45
	for room_variant in room_records:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var width := maxf(float(room.get("width", 0.0)), 0.0)
		var depth := maxf(float(room.get("height", 0.0)), 0.0)
		if width < 1.0 or depth < 1.0:
			continue
		var panel := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(minf(width * 0.42, 2.8), 0.045, minf(depth * 0.24, 1.25))
		panel.mesh = mesh
		panel.material_override = panel_material
		panel.position = Vector3(float(room.get("x", 0.0)) + width * 0.5, WALL_HEIGHT - 0.08, float(room.get("y", 0.0)) + depth * 0.5)
		add_child(panel)

func _build_room_lighting(room_records: Array) -> void:
	for room_variant in room_records:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var width := maxf(float(room.get("width", 0.0)), 0.0)
		var depth := maxf(float(room.get("height", 0.0)), 0.0)
		if width < 1.5 or depth < 1.5:
			continue
		var light := OmniLight3D.new()
		light.name = "RoomLight_" + String(room.get("id", "room"))
		light.position = Vector3(float(room.get("x", 0.0)) + width * 0.5, WALL_HEIGHT - 0.25, float(room.get("y", 0.0)) + depth * 0.5)
		light.light_color = Color("#e5f1f4")
		light.light_energy = 0.65
		light.omni_range = clampf(maxf(width, depth) * 0.9, 4.0, 10.0)
		light.shadow_enabled = false
		add_child(light)

	var t := 0.3
	var x0 := floor_bounds.position.x
	var z0 := floor_bounds.position.y
	var x1 := floor_bounds.end.x
	var z1 := floor_bounds.end.y
	# The source geometry's outer boundary is enclosed; exterior openings are represented as doors.
	for spec in [
		[Vector3((x0+x1)*0.5, WALL_HEIGHT*0.5, z0), Vector3(x1-x0, WALL_HEIGHT, t)],
		[Vector3((x0+x1)*0.5, WALL_HEIGHT*0.5, z1), Vector3(x1-x0, WALL_HEIGHT, t)],
		[Vector3(x0, WALL_HEIGHT*0.5, (z0+z1)*0.5), Vector3(t, WALL_HEIGHT, z1-z0)],
		[Vector3(x1, WALL_HEIGHT*0.5, (z0+z1)*0.5), Vector3(t, WALL_HEIGHT, z1-z0)]
	]:
		_static_box(self, spec[0], spec[1], Color("#c7c5bf"))

func _build_doors(door_records: Array, wall_records: Array) -> void:
	var seen_positions: Array[Vector2] = []
	for door_variant in door_records:
		if not door_variant is Dictionary:
			continue
		var door: Dictionary = door_variant
		var id := String(door.get("id", ""))
		var x := float(door.get("x", 0.0))
		var z := float(door.get("y", 0.0))
		var door_position := Vector2(x, z)
		var duplicate_position := false
		for existing_position in seen_positions:
			if existing_position.distance_to(door_position) < 0.25:
				duplicate_position = true
				break
		if duplicate_position:
			continue
		seen_positions.append(door_position)
		var width := maxf(float(door.get("width", 1.5)), 1.0)
		var horizontal := true
		var nearest := INF
		for wall_variant in wall_records:
			if not wall_variant is Dictionary:
				continue
			var wall: Dictionary = wall_variant
			if String(wall.get("room_id", "")) != String(door.get("room_a", "")):
				continue
			var x1 := float(wall.get("x1", 0.0))
			var y1 := float(wall.get("y1", 0.0))
			var x2 := float(wall.get("x2", 0.0))
			var y2 := float(wall.get("y2", 0.0))
			var d := INF
			var h := true
			if is_equal_approx(y1, y2) and x >= minf(x1, x2)-0.1 and x <= maxf(x1, x2)+0.1:
				d = absf(z-y1)
			elif is_equal_approx(x1, x2) and z >= minf(y1, y2)-0.1 and z <= maxf(y1, y2)+0.1:
				d = absf(x-x1)
				h = false
			if d < nearest:
				nearest = d
				horizontal = h
		# Show each door leaf swung open beside its authored opening so the
		# first-person prototype can traverse the hospital without inventing
		# a door-interaction system at this stage.
		var panel_size := Vector3(0.12, 2.35, width) if horizontal else Vector3(width, 2.35, 0.12)
		var panel_pos := Vector3(x - width * 0.5, 1.18, z + width * 0.5) if horizontal else Vector3(x + width * 0.5, 1.18, z - width * 0.5)
		_static_box(self, panel_pos, panel_size, Color("#8b684d"), true).name = "Door_" + id

func _build_furnishing(item: Dictionary, room: Dictionary, catalogue: Array) -> void:
	var object_id := String(item.get("object_id", ""))
	var record: Dictionary = {}
	for candidate in catalogue:
		if candidate is Dictionary and String(candidate.get("id", "")) == object_id:
			record = candidate
			break
	var world_pos: Vector3
	if item.get("world_position", null) is Dictionary:
		var wp: Dictionary = item.get("world_position", {})
		world_pos = Vector3(float(wp.get("x", 0.0)), 0.0, float(wp.get("y", 0.0)))
	elif not room.is_empty():
		var pos: Dictionary = item.get("position", {})
		world_pos = Vector3(float(room.get("x", 0.0)) + float(pos.get("x", 0.5))*float(room.get("width", 0.0)), 0.0, float(room.get("y", 0.0)) + float(pos.get("y", 0.5))*float(room.get("height", 0.0)))
	else:
		return
	var footprint: Dictionary = item.get("footprint_normalized", {})
	var room_w := float(room.get("width", 2.0))
	var room_h := float(room.get("height", 2.0))
	var w := clampf(float(footprint.get("width", 0.1))*room_w*0.55, 0.25, 2.0)
	var d := clampf(float(footprint.get("height", 0.1))*room_h*0.55, 0.25, 2.0)
	var kind := object_id.to_lower()
	var group := Node3D.new()
	group.name = String(item.get("instance_id", object_id))
	group.position = world_pos
	group.rotation.y = deg_to_rad(float(item.get("rotation_deg", 0.0)))
	add_child(group)
	var color := _object_color(kind, String(record.get("category", "")))
	if kind.contains("bed") or kind.contains("stretcher") or kind.contains("patient_trolley"):
		var bed_depth := maxf(d, 1.35)
		_static_box(group, Vector3(0, 0.53, 0), Vector3(w, 0.16, bed_depth), Color("#78858a"), false)
		_static_box(group, Vector3(0, 0.68, 0), Vector3(w*0.94, 0.18, bed_depth*0.94), Color("#edf0ec"), false)
		_static_box(group, Vector3(0, 0.80, -bed_depth*0.34), Vector3(w*0.82, 0.08, 0.34), Color("#ffffff"), false)
		_static_box(group, Vector3(0, 0.98, -bed_depth*0.48), Vector3(w*0.92, 0.48, 0.07), Color("#d5dcde"), false)
		for side in [-1.0, 1.0]:
			_static_box(group, Vector3(side*w*0.48, 0.73, 0), Vector3(0.055, 0.34, bed_depth*0.7), Color("#aab5b8"), false)
			_static_box(group, Vector3(side*w*0.47, 0.22, 0), Vector3(0.06, 0.42, 0.06), Color("#65747a"), false)
			for z in [-0.42, 0.42]:
				_static_cylinder(group, Vector3(side*w*0.38, 0.10, z*bed_depth), 0.075, 0.12, Color("#343d42"))
		_static_box(group, Vector3(0, 0.34, bed_depth*0.38), Vector3(w*0.88, 0.07, 0.06), Color("#aab5b8"), false)
	elif kind.contains("wheelchair"):
		_static_box(group, Vector3(0, 0.55, 0), Vector3(w*0.72, 0.10, d*0.72), Color("#283c46"), false)
		_static_box(group, Vector3(0, 0.92, -d*0.35), Vector3(w*0.72, 0.72, 0.08), Color("#283c46"), false)
		for side in [-1.0, 1.0]:
			_static_cylinder(group, Vector3(side*w*0.48, 0.42, 0), 0.38, 0.07, Color("#20282d"))
			_static_cylinder(group, Vector3(side*w*0.34, 0.18, d*0.35), 0.13, 0.06, Color("#20282d"))
	elif kind.contains("chair") or kind.contains("stool") or kind.contains("recliner"):
		_static_box(group, Vector3(0, 0.52, 0), Vector3(w, 0.14, d), color, false)
		_static_box(group, Vector3(0, 0.95, -d*0.42), Vector3(w, 0.75, 0.13), color.darkened(0.12), false)
		_static_box(group, Vector3(0, 0.62, d*0.42), Vector3(w*0.88, 0.10, 0.12), color.lightened(0.08), false)
		_add_legs(group, w, d, 0.48)
	elif kind.contains("cabinet") or kind.contains("locker") or kind.contains("cupboard") or kind.contains("wardrobe"):
		_static_box(group, Vector3(0, 0.95, 0), Vector3(w, 1.9, d), Color("#c4ccce"), false)
		_static_box(group, Vector3(0, 0.95, d*0.52), Vector3(w*0.88, 1.72, 0.035), color, false)
		for side in [-1.0, 1.0]:
			_static_box(group, Vector3(side*w*0.2, 0.98, d*0.55), Vector3(0.035, 0.16, 0.035), Color("#58676d"), false)
	elif kind.contains("monitor") or kind.contains("display") or kind.contains("computer") or kind.contains("television"):
		_static_box(group, Vector3(0, 0.78, 0), Vector3(w*0.8, 0.12, d*0.7), Color("#4d5b60"), false)
		_static_box(group, Vector3(0, 1.25, 0), Vector3(w, 0.62, 0.10), Color("#26343a"), false)
		var screen := _static_box(group, Vector3(0, 1.25, 0.058), Vector3(w*0.88, 0.49, 0.012), Color("#8bc4d0"), false)
		var screen_mat := _material(Color("#8bc4d0"), 0.3)
		screen_mat.emission_enabled = true
		screen_mat.emission = Color("#397b8c")
		screen_mat.emission_energy_multiplier = 0.35
		screen.material_override = screen_mat
		_static_box(group, Vector3(0, 0.39, 0), Vector3(0.10, 0.62, 0.10), Color("#65747a"), false)
	elif kind.contains("cart") or kind.contains("trolley") or kind.contains("instrument") or kind.contains("delivery_unit"):
		_static_box(group, Vector3(0, 0.82, 0), Vector3(w, 0.10, d), Color("#d9e0e1"), false)
		_static_box(group, Vector3(0, 0.48, 0), Vector3(w*0.9, 0.48, d*0.9), color, false)
		_static_box(group, Vector3(0, 1.08, 0), Vector3(w*0.88, 0.08, d*0.88), Color("#e8eeee"), false)
		_add_legs(group, w, d, 0.42)
	elif kind.contains("table") or kind.contains("desk") or kind.contains("bench") or kind.contains("exam"):
		_static_box(group, Vector3(0, 0.76, 0), Vector3(w, 0.14, d), Color("#e5e9e7"), false)
		_static_box(group, Vector3(0, 0.86, 0), Vector3(w*0.9, 0.06, d*0.9), color, false)
		_add_legs(group, w, d, 0.7)
	elif kind.contains("bin") or kind.contains("basket") or kind.contains("bucket"):
		_static_cylinder(group, Vector3(0, 0.42, 0), 0.28, 0.82, color)
		_static_cylinder(group, Vector3(0, 0.84, 0), 0.30, 0.055, Color("#4e5c60"))
	elif kind.contains("curtain"):
		_static_box(group, Vector3(0, 1.45, 0), Vector3(w, 2.7, maxf(d*0.22, 0.04)), Color("#b9c7d0"), false)
		_static_box(group, Vector3(0, 2.82, 0), Vector3(w*1.12, 0.06, 0.08), Color("#89999f"), false)
	else:
		var height := 0.9
		if kind.contains("dispenser") or kind.contains("handset") or kind.contains("whiteboard") or kind.contains("display") or kind.contains("mirror") or kind.contains("light"):
			height = 0.45
		if kind.contains("wall") or kind.contains("headwall") or kind.contains("sign"):
			height = 0.6
		_static_box(group, Vector3(0, height*0.5+0.25, 0), Vector3(maxf(w,0.25), height, maxf(d,0.18)), color, false)
	group.set_meta("object_id", object_id)
	group.set_meta("instance_id", String(item.get("instance_id", object_id)))
	group.set_meta("room_id", String(item.get("room_id", room.get("id", ""))))
	group.set_meta("footprint_width", w)
	group.set_meta("footprint_depth", d)
	var pick_body := StaticBody3D.new()
	pick_body.name = "LayoutSelectionCollider"
	pick_body.collision_layer = 2
	pick_body.collision_mask = 0
	var pick_shape := CollisionShape3D.new()
	var pick_box := BoxShape3D.new()
	pick_box.size = Vector3(maxf(w, 0.3), 1.8, maxf(d, 0.3))
	pick_shape.shape = pick_box
	pick_shape.position.y = 0.9
	pick_body.add_child(pick_shape)
	group.add_child(pick_body)
	object_nodes.append(group)
	# Register every supported prop family. Each model is applied to every
	# matching instance on this active floor; other floors do the same when loaded.
	var asset_id := _asset_category_for_object(object_id)
	if not asset_id.is_empty():
		if not asset_targets.has(asset_id):
			asset_targets[asset_id] = []
		asset_targets[asset_id].append(group)

func _add_legs(parent: Node3D, width: float, depth: float, height: float) -> void:
	for x in [-0.38, 0.38]:
		for z in [-0.38, 0.38]:
			_static_box(parent, Vector3(float(x)*width, height*0.5, float(z)*depth), Vector3(0.07, height, 0.07), Color("#6f777b"), false)

func _static_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius*0.88
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(color)
	node.position = pos
	parent.add_child(node)

func _object_color(kind: String, category: String) -> Color:
	if kind.contains("bed") or kind.contains("stretcher"): return Color("#dce2e3")
	if kind.contains("chair") or kind.contains("sofa"): return Color("#527b88")
	if kind.contains("cabinet") or kind.contains("locker"): return Color("#b5bdc0")
	if kind.contains("medical") or category.contains("medical") or category.contains("diagnostic"): return Color("#d6e2e5")
	if kind.contains("bin") or kind.contains("waste"): return Color("#667b70")
	if kind.contains("curtain"): return Color("#a8bec8")
	if kind.contains("light") or kind.contains("display") or kind.contains("monitor"): return Color("#3b535e")
	return Color("#aeb9bc")


func _asset_category_for_object(object_id: String) -> String:
	var kind := object_id.to_lower()
	if kind.contains("wheelchair"):
		return "wheelchair"
	if kind.contains("stretcher") or kind.contains("patient_trolley"):
		return "gurney"
	if (kind.contains("bed") and not kind.contains("bedside")) or kind == "birthing_bed":
		return "bed"
	if kind.contains("ct_scanner") or kind.contains("mri_scanner"):
		return "ct_scanner"
	if kind.contains("ecg"):
		return "ecg"
	if kind.contains("ultrasound"):
		return "ultrasound"
	if kind.contains("mammography"):
		return "mammography"
	if kind.contains("anesthesia"):
		return "anesthesia"
	if kind.contains("oxygen"):
		return "oxygen"
	if kind == "toilet":
		return "toilet"
	if kind.contains("refrigerator"):
		return "refrigerator"
	if kind.contains("fire_extinguisher"):
		return "fire_extinguisher"
	if kind.contains("surgical_light") or kind.contains("dental_operating_light"):
		return "surgical_light"
	if kind == "hand_hygiene_dispenser":
		return "sanitizer"
	if kind == "commercial_laundry_washer":
		return "washer"
	if kind == "commercial_laundry_dryer":
		return "dryer"
	if kind == "dishwasher":
		return "dishwasher"
	if kind == "commercial_oven":
		return "oven"
	if kind == "commercial_range":
		return "range"
	if kind == "whiteboard" or kind == "status_whiteboard":
		return "whiteboard"
	if kind.contains("bookshelf") or kind.contains("literature_rack"):
		return "bookshelf"
	if kind.contains("sink") or kind.contains("washbasin"):
		return "sink"
	if kind.contains("overbed_table") or kind.contains("round_table") or kind.contains("rectangular_table") or kind.contains("low_table") or kind.contains("office_desk") or kind.contains("reception_desk") or kind.contains("counter") or kind.contains("food_prep_table") or kind.contains("laboratory_bench"):
		return "table"
	if kind.contains("monitor") or kind.contains("digital_information_display") or kind == "television" or kind.contains("display_screen"):
		return "monitor"
	if kind.contains("cart") or kind.contains("trolley") or kind.contains("delivery_unit"):
		return "crash_cart"
	if kind.contains("privacy_screen") or kind.contains("mobile_lead_screen") or kind.contains("changing_cubicle"):
		return "privacy_screen"
	if kind.contains("bin") or kind.contains("waste") or kind.contains("hamper") or kind.contains("basket") or kind.contains("sharps_container"):
		return "waste_bin"
	if kind.contains("cabinet") or kind.contains("locker") or kind.contains("cupboard") or kind.contains("wardrobe") or kind.contains("shelving"):
		return "cabinet"
	if kind.contains("exam") or kind.contains("couch") or kind.contains("operating_table") or kind.contains("treatment_table") or kind.contains("linen_sorting_table") or kind.contains("radiographic_patient_table"):
		return "exam_table"
	if kind.contains("chair") or kind.contains("stool") or kind.contains("sofa") or kind.contains("seating") or kind.contains("bench"):
		return "chair"
	return ""

func _start_external_assets() -> void:
	if asset_loading_started:
		return
	asset_loading_started = true
	var cache_dir := ProjectSettings.globalize_path("user://zombie_hospital_assets")
	var dir_error := DirAccess.make_dir_recursive_absolute(cache_dir)
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		push_warning("Could not create external asset cache; all procedural props will remain.")
		return
	var total_replaced := 0
	for asset_variant in EXTERNAL_ASSETS:
		var asset: Dictionary = asset_variant
		var asset_id := String(asset.get("id", ""))
		var targets: Array = asset_targets.get(asset_id, [])
		if targets.is_empty():
			continue
		var cache_path := "user://zombie_hospital_assets/" + String(asset.get("cache", ""))
		if not FileAccess.file_exists(cache_path):
			var downloaded := await _download_external_asset(String(asset.get("url", "")), cache_path, asset_id)
			if not downloaded:
				continue
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		var load_error := document.append_from_file(cache_path, state)
		if load_error != OK:
			push_warning("Could not import " + asset_id + " GLB: " + error_string(load_error) + ". Keeping procedural props.")
			continue
		var template := document.generate_scene(state)
		if template == null:
			push_warning(asset_id + " GLB produced no scene; keeping procedural props.")
			continue
		var fit_size: Vector3 = asset.get("fit", Vector3.ONE)
		var replaced := await _replace_asset_targets(targets, template, fit_size)
		asset_load_status[asset_id] = replaced
		total_replaced += replaced
		print("External ", asset_id, " model replaced ", replaced, " of ", targets.size(), " matching props.")
		await get_tree().process_frame
	print("External hospital asset pass complete: ", total_replaced, " props replaced across ", asset_load_status.size(), " model families. The instrument trolley download is skipped.")

func _download_external_asset(url: String, cache_path: String, asset_id: String) -> bool:
	var request := HTTPRequest.new()
	request.name = "HospitalAssetDownload_" + asset_id
	request.use_threads = true
	request.timeout = 60.0
	request.body_size_limit = 12 * 1024 * 1024
	request.max_redirects = 8
	add_child(request)
	var request_error := request.request(url)
	if request_error != OK:
		push_warning("Could not start " + asset_id + " download; keeping procedural props.")
		request.queue_free()
		return false
	var response: Array = await request.request_completed
	request.queue_free()
	var result := int(response[0])
	var response_code := int(response[1])
	var body: PackedByteArray = response[3]
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300 or body.size() < 20:
		push_warning(asset_id + " download failed; keeping procedural props.")
		return false
	if body.slice(0, 4) != PackedByteArray([0x67, 0x6c, 0x54, 0x46]):
		push_warning(asset_id + " response was not a GLB; keeping procedural props.")
		return false
	var file := FileAccess.open(cache_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not cache " + asset_id + "; keeping procedural props.")
		return false
	file.store_buffer(body)
	file.close()
	return true

func _replace_asset_targets(targets: Array, template: Node3D, target_size: Vector3) -> int:
	var replaced := 0
	for target_variant in targets:
		var target := target_variant as Node3D
		if not is_instance_valid(target):
			continue
		var instance := template.duplicate() as Node3D
		if instance == null:
			continue
		for child in target.get_children():
			target.remove_child(child)
			child.queue_free()
		target.add_child(instance)
		_fit_external_asset(instance, target_size)
		replaced += 1
		if replaced % 8 == 0:
			await get_tree().process_frame
	return replaced

func _fit_external_asset(root: Node3D, target_size: Vector3) -> void:
	var combined := AABB()
	var found_mesh := false
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var relative_transform := root.global_transform.affine_inverse() * mesh_instance.global_transform
		var mesh_bounds := relative_transform * mesh_instance.get_aabb()
		if not found_mesh:
			combined = mesh_bounds
			found_mesh = true
		else:
			combined = combined.merge(mesh_bounds)
	if not found_mesh or combined.size.length() <= 0.001:
		return
	var scale_factor := minf(target_size.x / maxf(combined.size.x, 0.001), minf(target_size.y / maxf(combined.size.y, 0.001), target_size.z / maxf(combined.size.z, 0.001)))
	root.scale = Vector3.ONE * scale_factor
	var center_x := combined.position.x + combined.size.x * 0.5
	var center_z := combined.position.z + combined.size.z * 0.5
	root.position = Vector3(-center_x * scale_factor, -combined.position.y * scale_factor, -center_z * scale_factor)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "TacticalPlayerCharacter"
	var start_room: Dictionary = {}
	var geometry := _load_json(PACKAGE + active_floor_id + "_geometry.json")
	if not geometry.get("rooms", []).is_empty():
		start_room = geometry.rooms[0]
	player.position = Vector3(float(start_room.get("x", 5.0)) + float(start_room.get("width", 4.0)) * 0.5, 0.0, float(start_room.get("y", 5.0)) + float(start_room.get("height", 4.0)) * 0.5)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.85
	player.add_child(collision)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.55
	body.mesh = body_mesh
	body.position.y = 0.82
	body.material_override = _material(Color("#3f7184"))
	player.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.72
	head.material_override = _material(Color("#d6b49a"))
	player.add_child(head)
	camera = Camera3D.new()
	camera.position = Vector3(0, camera_zoom_distance * 0.49, camera_zoom_distance)
	camera.rotation.x = pitch
	camera.current = true
	player.add_child(camera)
	add_child(player)
	_build_movement_ring()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	if moving_to_target and not arrange_mode:
		var offset := move_target - player.global_position
		offset.y = 0.0
		if offset.length() < 0.12:
			moving_to_target = false
			player.velocity = Vector3.ZERO
		else:
			var direction := offset.normalized()
			player.rotation.y = atan2(-direction.x, -direction.z)
			player.velocity.x = direction.x * MOVE_SPEED
			player.velocity.z = direction.z * MOVE_SPEED
			player.velocity.y = -0.1 if player.is_on_floor() else player.velocity.y - 20.0 * delta
			player.move_and_slide()
	else:
		player.velocity = Vector3.ZERO
		if not player.is_on_floor():
			player.velocity.y = -20.0 * delta
		player.move_and_slide()
	if movement_ring != null:
		movement_ring.global_position = Vector3(player.global_position.x, 0.035, player.global_position.z)
		movement_ring.scale = Vector3.ONE * (movement_remaining / TACTICAL_MOVE_RANGE)
	_update_status()
	_update_location_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if arrange_mode:
			_set_arrange_mode(false)
		else:
			_return_to_editor()
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_RIGHT:
			mouse_look_active = mouse.pressed
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mouse.pressed else Input.MOUSE_MODE_VISIBLE
		elif mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
			if arrange_mode:
				_begin_object_drag(mouse.position)
				if not dragging_object:
					mouse_look_active = true
			elif _is_inside_movement_range(mouse.position):
				_issue_tactical_move(mouse.position)
			else:
				mouse_look_active = true
		elif mouse.button_index == MOUSE_BUTTON_LEFT and not mouse.pressed:
			mouse_look_active = false
			if dragging_object:
				_finish_object_drag()
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_UP and mouse.pressed:
			_set_camera_zoom(camera_zoom_distance - 0.55)
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse.pressed:
			_set_camera_zoom(camera_zoom_distance + 0.55)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if dragging_object:
			_drag_selected_object(motion.position)
		elif mouse_look_active or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_apply_look(motion.relative)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			active_touches[touch.index] = touch.position
			if active_touches.size() == 2:
				_begin_pinch()
				look_touch_active = false
				if dragging_object:
					_finish_object_drag()
			elif active_touches.size() == 1:
				if arrange_mode:
					_begin_object_drag(touch.position)
					if not dragging_object:
						look_touch_active = true
						last_look_position = touch.position
				elif _is_inside_movement_range(touch.position):
					_issue_tactical_move(touch.position)
					look_touch_active = false
				else:
					look_touch_active = true
					last_look_position = touch.position
		else:
			active_touches.erase(touch.index)
			if active_touches.size() < 2:
				pinch_start_distance = 0.0
			if active_touches.is_empty():
				look_touch_active = false
				if dragging_object:
					_finish_object_drag()
			elif active_touches.size() == 1:
				var remaining_position: Vector2 = active_touches.values()[0]
				last_look_position = remaining_position
				look_touch_active = true
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		active_touches[drag.index] = drag.position
		if active_touches.size() >= 2:
			_update_pinch()
		elif dragging_object:
			_drag_selected_object(drag.position)
		elif look_touch_active:
			_apply_look(drag.relative)

func _is_inside_movement_range(screen_position: Vector2) -> bool:
	if arrange_mode or movement_remaining <= 0.05:
		return false
	var point: Variant = _screen_floor_point(screen_position)
	if point == null:
		return false
	var destination: Vector3 = point
	var distance := Vector2(destination.x - player.global_position.x, destination.z - player.global_position.z).length()
	return distance >= 0.15 and distance <= movement_remaining + 0.02

func _begin_pinch() -> void:
	var positions: Array = active_touches.values()
	if positions.size() < 2:
		return
	pinch_start_distance = (positions[0] as Vector2).distance_to(positions[1] as Vector2)
	pinch_start_zoom = camera_zoom_distance

func _update_pinch() -> void:
	var positions: Array = active_touches.values()
	if positions.size() < 2:
		return
	var current_distance := (positions[0] as Vector2).distance_to(positions[1] as Vector2)
	if pinch_start_distance <= 1.0:
		_begin_pinch()
		return
	# Fingers moving apart zoom in; moving together zoom out.
	var zoom_ratio := pinch_start_distance / maxf(current_distance, 1.0)
	_set_camera_zoom(pinch_start_zoom * zoom_ratio)

func _set_camera_zoom(distance: float) -> void:
	camera_zoom_distance = clampf(distance, 2.2, 10.0)
	if camera != null:
		camera.position = Vector3(0.0, camera_zoom_distance * 0.49, camera_zoom_distance)

func _apply_look(relative: Vector2) -> void:
	yaw -= relative.x * LOOK_SENSITIVITY
	pitch = clampf(pitch - relative.y * LOOK_SENSITIVITY, deg_to_rad(-35), deg_to_rad(-5))
	player.rotation.y = yaw
	camera.rotation.x = pitch

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	layer.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	var back := Button.new()
	back.text = "← Map editor"
	back.pressed.connect(_return_to_editor)
	row.add_child(back)
	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color("#26343a"))
	row.add_child(status_label)
	for i in range(FLOOR_IDS.size()):
		var floor_button := Button.new()
		floor_button.text = FLOOR_LABELS[i]
		floor_button.pressed.connect(_switch_floor.bind(FLOOR_IDS[i]))
		row.add_child(floor_button)
	var controls := HBoxContainer.new()
	controls.position = Vector2(12, 62)
	layer.add_child(controls)
	arrange_button = Button.new()
	arrange_button.text = "Arrange Room"
	arrange_button.pressed.connect(func(): _set_arrange_mode(not arrange_mode))
	controls.add_child(arrange_button)
	var rotate := Button.new()
	rotate.text = "Rotate Selected"
	rotate.pressed.connect(_rotate_selected_object)
	controls.add_child(rotate)
	var save := Button.new()
	save.text = "Save Layout"
	save.pressed.connect(_save_layout_working_copy)
	controls.add_child(save)
	var export_button := Button.new()
	export_button.text = "Copy Layout JSON"
	export_button.pressed.connect(_export_layout_json)
	controls.add_child(export_button)
	var reset := Button.new()
	reset.text = "Reset Movement"
	reset.pressed.connect(_reset_movement)
	controls.add_child(reset)
	var location_panel := PanelContainer.new()
	location_panel.name = "RoomAndSelectionHUD"
	location_panel.position = Vector2(12, 108)
	location_panel.custom_minimum_size = Vector2(410, 62)
	location_panel.z_index = 80
	location_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color(0.91, 0.94, 0.95, 0.96)
	hud_style.corner_radius_top_left = 7
	hud_style.corner_radius_top_right = 7
	hud_style.corner_radius_bottom_left = 7
	hud_style.corner_radius_bottom_right = 7
	hud_style.content_margin_left = 10.0
	hud_style.content_margin_right = 10.0
	hud_style.content_margin_top = 6.0
	hud_style.content_margin_bottom = 6.0
	location_panel.add_theme_stylebox_override("panel", hud_style)
	layer.add_child(location_panel)
	var location_stack := VBoxContainer.new()
	location_stack.add_theme_constant_override("separation", 3)
	location_panel.add_child(location_stack)
	room_label = Label.new()
	room_label.text = "ROOM: locating…"
	room_label.add_theme_font_size_override("font_size", 19)
	room_label.add_theme_color_override("font_color", Color("#17252b"))
	location_stack.add_child(room_label)
	selected_label = Label.new()
	selected_label.text = "SELECTED: none"
	selected_label.add_theme_font_size_override("font_size", 16)
	selected_label.add_theme_color_override("font_color", Color("#765000"))
	location_stack.add_child(selected_label)
	var hint := Label.new()
	hint.text = "Tap within the green circle to move • Drag right side to rotate camera • Arrange Room to move furnishings"
	hint.position = Vector2(14, 178)
	hint.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(hint)
	_build_touch_controls(layer)
	_update_status()
	_update_location_hud()

func _build_touch_controls(_layer: CanvasLayer) -> void:
	# Tactical movement is destination-based; the old free-movement D-pad is removed.
	pass

func _set_touch_direction(label: String, pressed: bool) -> void:
	var delta := Vector2.ZERO
	if label == "↑": delta.y = -1
	elif label == "↓": delta.y = 1
	elif label == "←": delta.x = -1
	elif label == "→": delta.x = 1
	if pressed:
		touch_move += delta
	else:
		touch_move -= delta
	touch_move = touch_move.limit_length(1.0)

func _switch_floor(floor_id: String) -> void:
	if floor_id == active_floor_id:
		return
	active_floor_id = floor_id
	get_tree().root.set_meta("zombie_hospital_active_floor", floor_id)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

func _return_to_editor() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://completed_v0_7/prototype.tscn")

func _build_movement_ring() -> void:
	var ring_mesh := ImmediateMesh.new()
	var ring_material := _material(Color("#42d8a0"))
	ring_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, ring_material)
	for i in range(65):
		var angle := TAU * float(i) / 64.0
		ring_mesh.surface_add_vertex(Vector3(cos(angle) * TACTICAL_MOVE_RANGE, 0.0, sin(angle) * TACTICAL_MOVE_RANGE))
	ring_mesh.surface_end()
	movement_ring = MeshInstance3D.new()
	movement_ring.name = "TacticalMovementRange"
	movement_ring.mesh = ring_mesh
	add_child(movement_ring)

func _screen_floor_point(screen_position: Vector2) -> Variant:
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position)
	return Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)

func _issue_tactical_move(screen_position: Vector2) -> void:
	if movement_remaining <= 0.05:
		return
	var point: Variant = _screen_floor_point(screen_position)
	if point == null:
		return
	var destination: Vector3 = point
	var distance := Vector2(destination.x - player.global_position.x, destination.z - player.global_position.z).length()
	if distance < 0.15 or distance > movement_remaining + 0.02:
		return
	move_target = Vector3(destination.x, 0.0, destination.z)
	movement_remaining = maxf(0.0, movement_remaining - distance)
	moving_to_target = true

func _begin_object_drag(screen_position: Vector2) -> void:
	# Select from every authored furnishing root, independent of child collider hits.
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position).normalized()
	var best: Node3D = null
	var best_distance := INF
	for candidate in object_nodes:
		if candidate == null or not is_instance_valid(candidate):
			continue
		var target := candidate.global_position + Vector3.UP * 0.8
		var offset := target - origin
		var along := offset.dot(direction)
		if along <= 0.0 or along > 100.0:
			continue
		var nearest_point := origin + direction * along
		var width := float(candidate.get_meta("footprint_width", 0.5))
		var depth := float(candidate.get_meta("footprint_depth", 0.5))
		var radius := maxf(0.7, Vector2(width, depth).length() * 0.7)
		if target.distance_to(nearest_point) <= radius and along < best_distance:
			best = candidate
			best_distance = along
	if best == null:
		return
	selected_object = best
	dragging_object = true
	_update_location_hud()
	_drag_selected_object(screen_position)

func _drag_selected_object(screen_position: Vector2) -> void:
	if not dragging_object or selected_object == null:
		return
	var point: Variant = _screen_floor_point(screen_position)
	if point == null:
		return
	var destination: Vector3 = point
	# Room identity never restricts placement; only the authored floor boundary does.
	var half_w := float(selected_object.get_meta("footprint_width", 0.3)) * 0.5
	var half_d := float(selected_object.get_meta("footprint_depth", 0.3)) * 0.5
	destination.x = clampf(destination.x, floor_bounds.position.x + half_w, floor_bounds.end.x - half_w)
	destination.z = clampf(destination.z, floor_bounds.position.y + half_d, floor_bounds.end.y - half_d)
	selected_object.global_position = Vector3(destination.x, 0.0, destination.z)
	_update_location_hud()

func _finish_object_drag() -> void:
	dragging_object = false
	_update_location_hud()

func _rotate_selected_object() -> void:
	if selected_object != null:
		selected_object.rotation.y += deg_to_rad(90.0)

func _set_arrange_mode(enabled: bool) -> void:
	arrange_mode = enabled
	moving_to_target = false
	if movement_ring != null:
		movement_ring.visible = not enabled
	if arrange_button != null:
		arrange_button.text = "Finish Arranging" if enabled else "Arrange Room"
	_update_status()
	_update_location_hud()

func _layout_export_data() -> Dictionary:
	var result := {"schema_version": 1, "floor_id": active_floor_id, "mode": "working_copy_not_finalized", "objects": []}
	for node in object_nodes:
		if not is_instance_valid(node):
			continue
		var position := node.global_position
		result.objects.append({
			"instance_id": String(node.get_meta("instance_id", node.name)),
			"object_id": String(node.get_meta("object_id", "")),
			"room_id": String(node.get_meta("room_id", "")),
			"world_position": {"x": snappedf(position.x, 0.001), "y": snappedf(position.z, 0.001)},
			"rotation_deg": snappedf(rad_to_deg(node.rotation.y), 0.1)
		})
	return result

func _save_layout_working_copy() -> void:
	var file := FileAccess.open("user://layout_working_" + active_floor_id + ".json", FileAccess.WRITE)
	if file == null:
		push_warning("Could not save layout working copy.")
		return
	file.store_string(JSON.stringify(_layout_export_data(), "\t"))
	file.close()
	if status_label != null:
		status_label.text = "Working layout saved locally — not finalized"

func _export_layout_json() -> void:
	DisplayServer.clipboard_set(JSON.stringify(_layout_export_data(), "\t"))
	if status_label != null:
		status_label.text = "Layout JSON copied — paste it into ChatGPT for review"

func _reset_movement() -> void:
	movement_remaining = TACTICAL_MOVE_RANGE
	moving_to_target = false
	_update_status()

func _update_status() -> void:
	if status_label != null:
		var mode := "ARRANGE" if arrange_mode else "TACTICAL"
		status_label.text = mode + " • Movement " + str(snappedf(movement_remaining, 0.1)) + " / " + str(TACTICAL_MOVE_RANGE) + " units"

func _update_location_hud() -> void:
	if player == null or room_label == null:
		return
	var point := Vector2(player.global_position.x, player.global_position.z)
	var current_room := "Corridor / Open Area"
	for room_variant in room_records:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var bounds := Rect2(float(room.get("x", 0.0)), float(room.get("y", 0.0)), float(room.get("width", 0.0)), float(room.get("height", 0.0)))
		if bounds.has_point(point):
			current_room = String(room.get("name", room.get("room_name", room.get("id", "Room"))))
			break
	room_label.text = "ROOM: " + current_room
	if selected_label != null:
		var selected_name := "none"
		if selected_object != null and is_instance_valid(selected_object):
			selected_name = String(selected_object.get_meta("object_id", selected_object.name)).replace("_", " ").capitalize()
		selected_label.text = "SELECTED: " + selected_name
