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

var player: CharacterBody3D
var camera: Camera3D
var status_label: Label
var room_label: Label
var holding_label: Label
var room_records: Array = []
var held_object: Node3D = null
var held_object_name := ""
var movable_objects: Array[Node3D] = []
var touch_move := Vector2.ZERO
var look_touch_active := false
var last_look_position := Vector2.ZERO
var yaw := 0.0
var pitch := 0.0
var floor_bounds := Rect2(0, 0, 96, 65.37)

func _ready() -> void:
	if get_tree().root.has_meta("zombie_hospital_active_floor"):
		active_floor_id = String(get_tree().root.get_meta("zombie_hospital_active_floor"))
	_configure_input()
	_load_and_build_world()
	_build_player()
	_build_interface()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _configure_input() -> void:
	_add_key_action("move_forward", [KEY_W, KEY_UP])
	_add_key_action("move_back", [KEY_S, KEY_DOWN])
	_add_key_action("move_left", [KEY_A, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])
	_add_key_action("interact", [KEY_E])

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
	var display_name := String(record.get("name", record.get("display_name", object_id.replace("_", " ").capitalize())))
	group.set_meta("display_name", display_name)
	# The catalogue's placement_type is the authority: freestanding items
	# can be picked up; mounted, built-in and architectural items stay fixed.
	var placement_type := String(record.get("placement_type", "freestanding"))
	var is_fixed := placement_type != "freestanding"
	if not is_fixed:
		var pick_body := StaticBody3D.new()
		pick_body.name = "PickupCollision"
		# Dedicated pickup layer keeps walls and floor from blocking the interaction ray.
		pick_body.collision_layer = 2
		pick_body.collision_mask = 0
		pick_body.position = Vector3(0, 1.0, 0)
		pick_body.set_meta("pickup_owner", group.get_instance_id())
		var pick_shape_node := CollisionShape3D.new()
		var pick_shape := BoxShape3D.new()
		pick_shape.size = Vector3(maxf(w, 0.45), 2.0, maxf(d, 0.45))
		pick_shape_node.shape = pick_shape
		pick_body.add_child(pick_shape_node)
		group.add_child(pick_body)
		group.set_meta("liftable", true)
		movable_objects.append(group)
	else:
		group.set_meta("liftable", false)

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

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "FirstPersonPlayer"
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
	camera = Camera3D.new()
	camera.position.y = 1.55
	camera.current = true
	player.add_child(camera)
	add_child(player)

func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_vector.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input_vector += touch_move
	input_vector = input_vector.limit_length(1.0)
	var direction := (player.global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 20.0 * _delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	_update_location_hud()
	if held_object != null and is_instance_valid(held_object):
		held_object.global_position = camera.global_position + (-camera.global_transform.basis.z * 1.15) + (camera.global_transform.basis.x * 0.42) - (camera.global_transform.basis.y * 0.28)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_return_to_editor()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_E:
		_interact_with_object()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and touch.position.x > get_viewport().get_visible_rect().size.x * 0.35:
			look_touch_active = true
			last_look_position = touch.position
		elif not touch.pressed:
			look_touch_active = false
	elif event is InputEventScreenDrag and look_touch_active:
		var drag := event as InputEventScreenDrag
		_apply_look(drag.relative)

func _apply_look(relative: Vector2) -> void:
	yaw -= relative.x * LOOK_SENSITIVITY
	pitch = clampf(pitch - relative.y * LOOK_SENSITIVITY, deg_to_rad(-78), deg_to_rad(78))
	player.rotation.y = yaw
	camera.rotation.x = pitch

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(300, 54)
	layer.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	var back := Button.new()
	back.text = "← Map editor"
	back.pressed.connect(_return_to_editor)
	row.add_child(back)
	status_label = Label.new()
	status_label.text = FLOOR_LABELS[FLOOR_IDS.find(active_floor_id)] + " FLOOR  •  WASD + mouse / touch-look"
	room_label = Label.new()
	# Dedicated opaque HUD panel: room and held-object lines stay readable
	# and no longer overlap the movement hint.
	var location_panel := PanelContainer.new()
	location_panel.name = "LocationAndHoldingHUD"
	location_panel.position = Vector2(12, 72)
	location_panel.custom_minimum_size = Vector2(420, 76)
	location_panel.z_index = 100
	location_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(location_panel)
	var location_stack := VBoxContainer.new()
	location_stack.add_theme_constant_override("separation", 5)
	location_panel.add_child(location_stack)
	room_label = Label.new()
	room_label.text = "ROOM: locating…"
	room_label.add_theme_color_override("font_color", Color("#17252b"))
	room_label.add_theme_font_size_override("font_size", 20)
	location_stack.add_child(room_label)
	holding_label = Label.new()
	holding_label.text = "HOLDING: nothing"
	holding_label.add_theme_color_override("font_color", Color("#8a5a00"))
	holding_label.add_theme_font_size_override("font_size", 18)
	location_stack.add_child(holding_label)
	status_label.add_theme_color_override("font_color", Color("#26343a"))
	row.add_child(status_label)
	for i in range(FLOOR_IDS.size()):
		var floor_button := Button.new()
		floor_button.text = FLOOR_LABELS[i]
		floor_button.pressed.connect(_switch_floor.bind(FLOOR_IDS[i]))
		row.add_child(floor_button)
	var hint := Label.new()
	hint.text = "WASD: move  •  Mouse: look  •  Esc: return  •  Touch: drag right side to look"
	hint.position = Vector2(14, 146)
	hint.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(hint)
	_build_touch_controls(layer)
	_update_location_hud()

func _build_touch_controls(layer: CanvasLayer) -> void:
	var pad := PanelContainer.new()
	pad.anchor_left = 0.0
	pad.anchor_top = 1.0
	pad.anchor_right = 0.0
	pad.anchor_bottom = 1.0
	pad.offset_left = 18
	pad.offset_top = -172
	pad.offset_right = 174
	pad.offset_bottom = -18
	layer.add_child(pad)
	var grid := GridContainer.new()
	grid.columns = 3
	pad.add_child(grid)
	for label in ["", "↑", "", "←", "↓", "→"]:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(44, 42)
		grid.add_child(button)
		if label != "":
			button.button_down.connect(_set_touch_direction.bind(label, true))
			button.button_up.connect(_set_touch_direction.bind(label, false))
	var interact_button := Button.new()
	interact_button.text = "PICK UP / DROP"
	interact_button.custom_minimum_size = Vector2(132, 54)
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -154
	interact_button.offset_right = -18
	interact_button.offset_top = -82
	interact_button.offset_bottom = -18
	interact_button.pressed.connect(_interact_with_object)
	layer.add_child(interact_button)

func _interact_with_object() -> void:
	if held_object != null and is_instance_valid(held_object):
		var held := held_object
		var drop_position := player.global_position + (-player.global_transform.basis.z * 1.35)
		drop_position.y = 0.0
		var old_transform := held.global_transform
		held.reparent(self)
		held.global_transform = old_transform
		held.global_position = drop_position
		held_object = null
		held_object_name = ""
		if holding_label != null:
			holding_label.text = "HOLDING: nothing"
		return

	# Select from the actual furnishing roots, not physics collision results.
	# The earlier raycast depended on child collision bodies and could miss
	# visible furniture even when the player was aiming directly at it.
	var ray_origin := camera.global_position
	var ray_direction := -camera.global_transform.basis.z.normalized()
	var best_object: Node3D = null
	var best_distance := 4.5
	for candidate in movable_objects:
		if candidate == null or not is_instance_valid(candidate):
			continue
		if candidate == held_object:
			continue
		# Furnishing roots sit on the floor, while the camera is at eye
		# height. Aim at the visible body of each object, not its floor pivot.
		var object_id := String(candidate.name).to_lower()
		var target_height := 0.75
		if object_id.contains("bed") or object_id.contains("trolley") or object_id.contains("stretcher"):
			target_height = 0.82
		var target_point := candidate.global_position + Vector3.UP * target_height
		var offset := target_point - ray_origin
		var forward_distance := offset.dot(ray_direction)
		if forward_distance < 0.0 or forward_distance > 4.5:
			continue
		var closest_point := ray_origin + ray_direction * forward_distance
		var lateral_distance := target_point.distance_to(closest_point)
		var target_radius := 0.9
		if object_id.contains("bed") or object_id.contains("trolley") or object_id.contains("stretcher"):
			target_radius = 1.45
		if lateral_distance <= target_radius and forward_distance < best_distance:
			best_distance = forward_distance
			best_object = candidate

	if best_object == null:
		return
	held_object = best_object
	held_object_name = String(best_object.get_meta("display_name", best_object.name))
	best_object.reparent(camera)
	best_object.position = Vector3(0.42, -0.28, -1.15)
	best_object.rotation = Vector3.ZERO
	if holding_label != null:
		holding_label.text = "HOLDING: " + held_object_name

func _update_location_hud() -> void:
	if player == null or room_label == null:
		return
	var point := Vector2(player.global_position.x, player.global_position.z)
	var found_name := "Corridor / Open Area"
	for room_variant in room_records:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var rect := Rect2(float(room.get("x", 0.0)), float(room.get("y", 0.0)), float(room.get("width", 0.0)), float(room.get("height", 0.0)))
		if rect.has_point(point):
			found_name = String(room.get("name", room.get("room_name", room.get("id", "Room"))))
			break
	room_label.text = "ROOM: " + found_name
	room_label.visible = true
	if holding_label != null:
		holding_label.visible = true
		holding_label.text = "HOLDING: " + held_object_name if held_object != null and is_instance_valid(held_object) else "HOLDING: nothing"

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
