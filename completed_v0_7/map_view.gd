class_name HospitalMapView
extends Control

signal room_selected(room_data: Dictionary)

var rooms: Array = []
var corridors: Array = []
var doors: Array = []
var walls: Array = []
var furnishings: Array = []
var room_records: Dictionary = {}
var selected_room_id: String = ""
var source_texture: Texture2D
var display_image: bool = false
var show_footprints: bool = true
var show_room_labels: bool = true
var zoom_factor: float = 1.0
var pan_offset: Vector2 = Vector2.ZERO
var map_scale: float = 1.0
var map_offset: Vector2 = Vector2.ZERO
var min_x: float = 0.0
var min_y: float = 0.0
var max_x: float = 100.0
var max_y: float = 100.0
var map_bounds: Dictionary = {}
var _panning: bool = false
var _last_pointer: Vector2 = Vector2.ZERO
var _touch_active: bool = false
var _touch_dragged: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	focus_mode = Control.FOCUS_ALL

func configure(geometry: Dictionary, manifest_template: Dictionary, texture: Texture2D, show_image: bool) -> void:
	rooms = geometry.get("rooms", [])
	map_bounds = geometry.get("map_bounds", {})
	corridors = geometry.get("corridors", [])
	doors = geometry.get("doors", [])
	walls = geometry.get("walls", [])
	furnishings.clear()
	room_records.clear()
	for room_variant: Variant in manifest_template.get("rooms", []):
		if room_variant is Dictionary:
			var room_record: Dictionary = room_variant
			room_records[String(room_record.get("room_id", ""))] = room_record
			for item_variant: Variant in room_record.get("objects", []):
				if item_variant is Dictionary:
					var item_copy: Dictionary = (item_variant as Dictionary).duplicate(true)
					item_copy["room_id"] = String(room_record.get("room_id", ""))
					furnishings.append(item_copy)
	source_texture = texture
	display_image = show_image
	selected_room_id = ""
	_fit_bounds()
	fit_view()
	queue_redraw()

func _fit_bounds() -> void:
	if not map_bounds.is_empty():
		min_x = float(map_bounds.get("x", 0.0))
		min_y = float(map_bounds.get("y", 0.0))
		max_x = min_x + float(map_bounds.get("width", 100.0))
		max_y = min_y + float(map_bounds.get("height", 100.0))
		return
	min_x = INF
	min_y = INF
	max_x = -INF
	max_y = -INF
	for room_variant: Variant in rooms:
		if room_variant is Dictionary:
			var room: Dictionary = room_variant
			var x: float = float(room.get("x", 0.0))
			var y: float = float(room.get("y", 0.0))
			min_x = minf(min_x, x)
			min_y = minf(min_y, y)
			max_x = maxf(max_x, x + float(room.get("width", 0.0)))
			max_y = maxf(max_y, y + float(room.get("height", 0.0)))
	for corridor_variant: Variant in corridors:
		if corridor_variant is Dictionary:
			var corridor: Dictionary = corridor_variant
			var x: float = float(corridor.get("x", 0.0))
			var y: float = float(corridor.get("y", 0.0))
			min_x = minf(min_x, x)
			min_y = minf(min_y, y)
			max_x = maxf(max_x, x + float(corridor.get("width", 0.0)))
			max_y = maxf(max_y, y + float(corridor.get("height", 0.0)))
	if rooms.is_empty():
		min_x = 0.0
		min_y = 0.0
		max_x = 100.0
		max_y = 100.0

func fit_view() -> void:
	zoom_factor = 1.0
	pan_offset = Vector2.ZERO
	queue_redraw()

func zoom_by(factor: float, anchor: Vector2 = Vector2.ZERO) -> void:
	var old_scale: float = map_scale
	var new_zoom: float = clampf(zoom_factor * factor, 0.25, 8.0)
	if is_zero_approx(old_scale) or is_equal_approx(new_zoom, zoom_factor):
		return
	var world_under_anchor: Vector2 = (anchor - map_offset) / old_scale
	zoom_factor = new_zoom
	var usable: Vector2 = size - Vector2(40.0, 40.0)
	var world: Vector2 = Vector2(max_x - min_x, max_y - min_y)
	var fit_scale: float = minf(usable.x / maxf(world.x, 1.0), usable.y / maxf(world.y, 1.0))
	map_scale = maxf(fit_scale, 0.01) * zoom_factor
	var rendered: Vector2 = world * map_scale
	map_offset = anchor - world_under_anchor * map_scale
	pan_offset = map_offset - (size - rendered) * 0.5
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#111821"), true)
	var usable: Vector2 = size - Vector2(40.0, 40.0)
	var world: Vector2 = Vector2(max_x - min_x, max_y - min_y)
	var fit_scale: float = minf(usable.x / maxf(world.x, 1.0), usable.y / maxf(world.y, 1.0))
	map_scale = maxf(fit_scale, 0.01) * zoom_factor
	var rendered: Vector2 = world * map_scale
	map_offset = (size - rendered) * 0.5 + pan_offset
	# The entire enclosed map is walkable floor by default. Rooms and furnishings
	# occupy this floor; corridor annotations are optional visual emphasis only.
	var floor_rect := _world_rect(min_x, min_y, max_x - min_x, max_y - min_y)
	draw_rect(floor_rect, Color("#343b40"), true)
	draw_rect(floor_rect, Color("#59646b"), false, 1.0)
	# Close the map perimeter while preserving any authored exterior doorway gaps.
	var perimeter_thickness: float = maxf(0.24 * map_scale, 2.0)
	_draw_perimeter_wall(true, min_y, min_x, max_x, perimeter_thickness)
	_draw_perimeter_wall(true, max_y, min_x, max_x, perimeter_thickness)
	_draw_perimeter_wall(false, min_x, min_y, max_y, perimeter_thickness)
	_draw_perimeter_wall(false, max_x, min_y, max_y, perimeter_thickness)
	if display_image and source_texture != null:
		var image_size: Vector2 = source_texture.get_size()
		if image_size.x > 0.0 and image_size.y > 0.0:
			# Crop the reference plan to the active map bounds. This keeps the
			# trimmed perimeter aligned with the visible source-plan area.
			var source_region := Rect2(Vector2(min_x, min_y) * 16.0, Vector2(max_x - min_x, max_y - min_y) * 16.0)
			var image_rect := _world_rect(min_x, min_y, max_x - min_x, max_y - min_y)
			draw_texture_rect_region(source_texture, image_rect, source_region, Color(0.72, 0.78, 0.82, 0.34))

	# Circulation is drawn beneath room footprints so the open public/staff paths remain visible.
	for corridor_variant: Variant in corridors:
		if not corridor_variant is Dictionary:
			continue
		var corridor: Dictionary = corridor_variant
		var corridor_rect := _world_rect(float(corridor.get("x", 0.0)), float(corridor.get("y", 0.0)), float(corridor.get("width", 0.0)), float(corridor.get("height", 0.0)))
		draw_rect(corridor_rect, Color(0.34, 0.48, 0.52, 0.24), true)
		draw_rect(corridor_rect, Color(0.48, 0.68, 0.72, 0.48), false, 1.0)
		if corridor_rect.size.x > 100.0 and corridor_rect.size.y > 18.0:
			var corridor_label: String = String(corridor.get("name", corridor.get("id", "")))
			draw_string(ThemeDB.fallback_font, corridor_rect.position + Vector2(4.0, 12.0), corridor_label.substr(0, 30), HORIZONTAL_ALIGNMENT_LEFT, minf(corridor_rect.size.x - 8.0, 260.0), 9, Color("#9fc2c8"))
	for room_variant: Variant in rooms:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var rid: String = String(room.get("id", ""))
		var rect: Rect2 = _world_rect(float(room.get("x", 0.0)), float(room.get("y", 0.0)), float(room.get("width", 0.0)), float(room.get("height", 0.0)))
		var is_selected: bool = rid == selected_room_id
		draw_rect(rect, Color(0.16, 0.42, 0.48, 0.22 if not is_selected else 0.44), true)
		draw_rect(rect, Color("#57d6dc") if is_selected else Color("#7d9ba8"), false, 1.4 if is_selected else 0.8)
		if show_room_labels and rect.size.x > 34.0 and rect.size.y > 17.0:
			var label: String = String(room.get("name", rid))
			draw_string(ThemeDB.fallback_font, rect.position + Vector2(4.0, 13.0), label.substr(0, 24), HORIZONTAL_ALIGNMENT_LEFT, minf(rect.size.x - 6.0, 240.0), 11, Color("#e5edf0"))
	# Draw actual wall segments, leaving authored openings clear for doors.
	for wall_variant: Variant in walls:
		if not wall_variant is Dictionary:
			continue
		var wall: Dictionary = wall_variant
		var x1: float = float(wall.get("x1", 0.0))
		var y1: float = float(wall.get("y1", 0.0))
		var x2: float = float(wall.get("x2", 0.0))
		var y2: float = float(wall.get("y2", 0.0))
		var thickness: float = maxf(float(wall.get("thickness", 0.18)) * map_scale, 1.5)
		var openings: Array = wall.get("openings", [])
		var wall_color: Color = Color("#d0d9df")
		if openings.is_empty():
			draw_line(_world_point(x1, y1), _world_point(x2, y2), wall_color, thickness, true)
		elif is_equal_approx(y1, y2):
			var wall_start: float = minf(x1, x2)
			var wall_end: float = maxf(x1, x2)
			var opening_ranges: Array[Vector2] = []
			for opening_variant: Variant in openings:
				if opening_variant is Dictionary:
					var opening: Dictionary = opening_variant
					var half_width: float = maxf(float(opening.get("width", 0.0)), 0.0) * 0.5
					var center: float = float(opening.get("center", (wall_start + wall_end) * 0.5))
					var range_start: float = clampf(center - half_width, wall_start, wall_end)
					var range_end: float = clampf(center + half_width, wall_start, wall_end)
					if range_end > range_start:
						opening_ranges.append(Vector2(range_start, range_end))
			opening_ranges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var cursor: float = wall_start
			for opening_range: Vector2 in opening_ranges:
				if opening_range.x > cursor:
					draw_line(_world_point(cursor, y1), _world_point(opening_range.x, y1), wall_color, thickness, true)
				cursor = maxf(cursor, opening_range.y)
			if cursor < wall_end:
				draw_line(_world_point(cursor, y1), _world_point(wall_end, y2), wall_color, thickness, true)
		else:
			var wall_start: float = minf(y1, y2)
			var wall_end: float = maxf(y1, y2)
			var opening_ranges: Array[Vector2] = []
			for opening_variant: Variant in openings:
				if opening_variant is Dictionary:
					var opening: Dictionary = opening_variant
					var half_width: float = maxf(float(opening.get("width", 0.0)), 0.0) * 0.5
					var center: float = float(opening.get("center", (wall_start + wall_end) * 0.5))
					var range_start: float = clampf(center - half_width, wall_start, wall_end)
					var range_end: float = clampf(center + half_width, wall_start, wall_end)
					if range_end > range_start:
						opening_ranges.append(Vector2(range_start, range_end))
			opening_ranges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var cursor: float = wall_start
			for opening_range: Vector2 in opening_ranges:
				if opening_range.x > cursor:
					draw_line(_world_point(x1, cursor), _world_point(x1, opening_range.x), wall_color, thickness, true)
				cursor = maxf(cursor, opening_range.y)
			if cursor < wall_end:
				draw_line(_world_point(x2, cursor), _world_point(x2, wall_end), wall_color, thickness, true)
	# Door locations are authored in geometry data; render a small marker at each opening.
	for door_variant: Variant in doors:
		if not door_variant is Dictionary:
			continue
		var door: Dictionary = door_variant
		var door_point := _world_point(float(door.get("x", 0.0)), float(door.get("y", 0.0)))
		var half_width: float = maxf(float(door.get("width", 1.0)) * map_scale * 0.5, 2.0)
		var door_is_horizontal: bool = true
		var nearest_wall_distance: float = INF
		var door_world_x: float = float(door.get("x", 0.0))
		var door_world_y: float = float(door.get("y", 0.0))
		for wall_variant: Variant in walls:
			if not wall_variant is Dictionary:
				continue
			var wall: Dictionary = wall_variant
			if String(wall.get("room_id", "")) != String(door.get("room_a", "")):
				continue
			var wx1: float = float(wall.get("x1", 0.0))
			var wy1: float = float(wall.get("y1", 0.0))
			var wx2: float = float(wall.get("x2", 0.0))
			var wy2: float = float(wall.get("y2", 0.0))
			var wall_distance: float = INF
			var wall_is_horizontal: bool = true
			if is_equal_approx(wy1, wy2) and door_world_x >= minf(wx1, wx2) - 0.1 and door_world_x <= maxf(wx1, wx2) + 0.1:
				wall_distance = absf(door_world_y - wy1)
				wall_is_horizontal = true
			elif is_equal_approx(wx1, wx2) and door_world_y >= minf(wy1, wy2) - 0.1 and door_world_y <= maxf(wy1, wy2) + 0.1:
				wall_distance = absf(door_world_x - wx1)
				wall_is_horizontal = false
			if wall_distance < nearest_wall_distance:
				nearest_wall_distance = wall_distance
				door_is_horizontal = wall_is_horizontal
		var door_axis: Vector2 = Vector2(half_width, 0.0) if door_is_horizontal else Vector2(0.0, half_width)
		draw_line(door_point - door_axis, door_point + door_axis, Color("#9de2b1"), 2.0, true)
		draw_circle(door_point, 2.0, Color("#d7ffe0"))
	for item_variant: Variant in furnishings:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant
		var world_x: float = 0.0
		var world_y: float = 0.0
		var room_width: float = 0.0
		var room_height: float = 0.0
		var is_world_anchored: bool = item.get("world_position", null) is Dictionary
		if item.get("world_position", null) is Dictionary:
			var world_position: Dictionary = item.get("world_position", {})
			world_x = float(world_position.get("x", 0.0))
			world_y = float(world_position.get("y", 0.0))
		else:
			var room_data: Dictionary = _geometry_room(String(item.get("room_id", "")))
			if room_data.is_empty():
				continue
			var pos_data: Dictionary = item.get("position", {})
			var nx: float = float(pos_data.get("x", 0.5))
			var ny: float = float(pos_data.get("y", 0.5))
			room_width = float(room_data.get("width", 0.0))
			room_height = float(room_data.get("height", 0.0))
			world_x = float(room_data.get("x", 0.0)) + nx * room_width
			world_y = float(room_data.get("y", 0.0)) + ny * room_height
		var center: Vector2 = _world_point(world_x, world_y)
		var is_prototype: bool = bool(item.get("prototype_only", false))
		var placement: String = String(item.get("placement_class", "interior"))
		var marker_color: Color = Color("#ff8b75") if is_prototype else (Color("#b59aff") if placement == "ceiling" else (Color("#8bc8ff") if placement == "wall_adjacent" else Color("#ffd36a")))
		if show_footprints and placement == "interior" and not is_world_anchored:
			var footprint: Dictionary = item.get("footprint_normalized", {})
			var fw: float = float(footprint.get("width", 0.0)) * room_width * map_scale
			var fh: float = float(footprint.get("height", 0.0)) * room_height * map_scale
			if fw > 0.0 and fh > 0.0:
				var half: Vector2 = Vector2(fw, fh) * 0.5
				var angle: float = deg_to_rad(float(item.get("rotation_deg", 0.0)))
				var points := PackedVector2Array()
				for corner: Vector2 in [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]:
					points.append(center + corner.rotated(angle))
				var fill_color: Color = Color(marker_color.r, marker_color.g, marker_color.b, 0.23)
				draw_colored_polygon(points, fill_color)
				var outline := PackedVector2Array(points)
				outline.append(points[0])
				draw_polyline(outline, marker_color, 1.0, true)
		else:
			var marker_radius: float = 3.2 if is_prototype else 2.0
			draw_circle(center, marker_radius, marker_color)
			if is_prototype:
				draw_arc(center, marker_radius + 2.0, 0.0, TAU, 16, marker_color, 1.0)


func _draw_perimeter_wall(horizontal: bool, fixed: float, start: float, finish: float, thickness: float) -> void:
	var openings: Array[Vector2] = []
	for door_variant: Variant in doors:
		if not door_variant is Dictionary:
			continue
		var door: Dictionary = door_variant
		var dx: float = float(door.get("x", 0.0))
		var dy: float = float(door.get("y", 0.0))
		var on_edge: bool = absf(dy - fixed) <= 0.25 if horizontal else absf(dx - fixed) <= 0.25
		if not on_edge:
			continue
		var center: float = dx if horizontal else dy
		var half_width: float = maxf(float(door.get("width", 1.5)) * 0.5, 0.0)
		var a: float = clampf(center - half_width, start, finish)
		var b: float = clampf(center + half_width, start, finish)
		if b > a:
			openings.append(Vector2(a, b))
	openings.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var cursor: float = start
	for opening: Vector2 in openings:
		if opening.x > cursor:
			var p1: Vector2 = _world_point(cursor, fixed) if horizontal else _world_point(fixed, cursor)
			var p2: Vector2 = _world_point(opening.x, fixed) if horizontal else _world_point(fixed, opening.x)
			draw_line(p1, p2, Color("#d0d9df"), thickness, true)
		cursor = maxf(cursor, opening.y)
	if cursor < finish:
		var p3: Vector2 = _world_point(cursor, fixed) if horizontal else _world_point(fixed, cursor)
		var p4: Vector2 = _world_point(finish, fixed) if horizontal else _world_point(fixed, finish)
		draw_line(p3, p4, Color("#d0d9df"), thickness, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_touch_active = true
			_touch_dragged = false
			_last_pointer = touch.position
		else:
			if _touch_active and not _touch_dragged:
				_select_room_at(touch.position)
			_touch_active = false
		accept_event()
	elif event is InputEventScreenDrag and _touch_active:
		var screen_drag: InputEventScreenDrag = event
		if screen_drag.relative.length_squared() > 1.0:
			_touch_dragged = true
		if _touch_dragged:
			pan_offset += screen_drag.relative
			queue_redraw()
		accept_event()
	elif event is InputEventMagnifyGesture:
		var magnify: InputEventMagnifyGesture = event
		zoom_by(magnify.factor, magnify.position)
		accept_event()
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP and mouse_event.pressed:
			zoom_by(1.18, mouse_event.position)
			accept_event()
		elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse_event.pressed:
			zoom_by(1.0 / 1.18, mouse_event.position)
			accept_event()
		elif mouse_event.button_index == MOUSE_BUTTON_MIDDLE or mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			_panning = mouse_event.pressed
			_last_pointer = mouse_event.position
			accept_event()
		elif mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			_select_room_at(mouse_event.position)
			accept_event()
	elif event is InputEventMouseMotion and _panning:
		var motion: InputEventMouseMotion = event
		pan_offset += motion.position - _last_pointer
		_last_pointer = motion.position
		queue_redraw()
		accept_event()

func _select_room_at(pointer: Vector2) -> void:
	if map_scale <= 0.0:
		return
	var world_point: Vector2 = (pointer - map_offset) / map_scale + Vector2(min_x, min_y)
	var best_room: Dictionary = {}
	var best_area: float = INF
	for room_variant: Variant in rooms:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var rect := Rect2(Vector2(float(room.get("x", 0.0)), float(room.get("y", 0.0))), Vector2(float(room.get("width", 0.0)), float(room.get("height", 0.0))))
		if rect.has_point(world_point) and rect.get_area() < best_area:
			best_room = room
			best_area = rect.get_area()
	selected_room_id = String(best_room.get("id", ""))
	room_selected.emit(best_room)
	queue_redraw()

func _world_rect(x: float, y: float, width: float, height: float) -> Rect2:
	return Rect2(_world_point(x, y), Vector2(width, height) * map_scale)

func _world_point(x: float, y: float) -> Vector2:
	return map_offset + Vector2((x - min_x) * map_scale, (y - min_y) * map_scale)

func _geometry_room(room_id: String) -> Dictionary:
	for room_variant: Variant in rooms:
		if room_variant is Dictionary and String(room_variant.get("id", "")) == room_id:
			return room_variant
	return {}
