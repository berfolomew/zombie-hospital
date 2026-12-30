class_name HospitalMapView
extends Control

var rooms: Array = []
var furnishings: Array = []
var room_records: Dictionary = {}
var selected_room_id: String = ""
var source_texture: Texture2D
var display_image: bool = true
var map_scale: float = 1.0
var map_offset: Vector2 = Vector2.ZERO
var min_x: float = 0.0
var min_y: float = 0.0
var max_x: float = 100.0
var max_y: float = 100.0

func configure(geometry: Dictionary, manifest_template: Dictionary, texture: Texture2D, show_image: bool) -> void:
	rooms = geometry.get("rooms", [])
	furnishings.clear()
	room_records.clear()
	for room_variant: Variant in manifest_template.get("rooms", []):
		if room_variant is Dictionary:
			var room_record: Dictionary = room_variant
			room_records[String(room_record.get("room_id", ""))] = room_record
			for item_variant: Variant in room_record.get("objects", []):
				if item_variant is Dictionary:
					furnishings.append(item_variant)
	source_texture = texture
	display_image = show_image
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
	if rooms.is_empty():
		min_x = 0.0
		min_y = 0.0
		max_x = 100.0
		max_y = 100.0
	queue_redraw()

func _draw() -> void:
	var usable: Vector2 = size - Vector2(40.0, 40.0)
	var world: Vector2 = Vector2(max_x - min_x, max_y - min_y)
	map_scale = minf(usable.x / maxf(world.x, 1.0), usable.y / maxf(world.y, 1.0))
	map_scale = maxf(map_scale, 0.1)
	var rendered: Vector2 = world * map_scale
	map_offset = (size - rendered) * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color("#111821"), true)
	if display_image and source_texture != null:
		var image_size: Vector2 = source_texture.get_size()
		var target: Rect2 = Rect2(map_offset, rendered)
		var scale_image: float = minf(target.size.x / image_size.x, target.size.y / image_size.y)
		var image_render: Vector2 = image_size * scale_image
		draw_texture_rect(source_texture, Rect2(target.position + (target.size - image_render) * 0.5, image_render), false, Color(0.34, 0.38, 0.42, 0.34))
	for room_variant: Variant in rooms:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var rid: String = String(room.get("id", ""))
		var rect: Rect2 = _world_rect(float(room.get("x", 0.0)), float(room.get("y", 0.0)), float(room.get("width", 0.0)), float(room.get("height", 0.0)))
		var is_selected: bool = rid == selected_room_id
		draw_rect(rect, Color(0.16, 0.42, 0.48, 0.22 if not is_selected else 0.44), true)
		draw_rect(rect, Color("#57d6dc") if is_selected else Color("#7d9ba8"), false, 1.4 if is_selected else 0.8)
		var label: String = String(room.get("name", rid))
		var font: Font = ThemeDB.fallback_font
		if font != null and rect.size.x > 30.0 and rect.size.y > 16.0:
			draw_string(font, rect.position + Vector2(4.0, 13.0), label.substr(0, 22), HORIZONTAL_ALIGNMENT_LEFT, minf(rect.size.x - 6.0, 220.0), 11, Color("#e5edf0"))
	for item_variant: Variant in furnishings:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant
		var room_id: String = String(item.get("room_id", ""))
		var room_data: Dictionary = _geometry_room(room_id)
		if room_data.is_empty():
			continue
		var pos_data: Dictionary = item.get("position", {})
		var nx: float = float(pos_data.get("x", 0.5))
		var ny: float = float(pos_data.get("y", 0.5))
		var px: float = float(room_data.get("x", 0.0)) + nx * float(room_data.get("width", 0.0))
		var py: float = float(room_data.get("y", 0.0)) + ny * float(room_data.get("height", 0.0))
		var center: Vector2 = _world_point(px, py)
		var is_prototype: bool = bool(item.get("prototype_only", false))
		var category_color: Color = Color("#ff8b75") if is_prototype else (Color("#ffd36a") if String(item.get("placement_class", "")) != "ceiling" else Color("#b59aff"))
		var marker_radius: float = 3.2 if is_prototype else 2.0
		draw_circle(center, marker_radius, category_color)
		if is_prototype:
			draw_arc(center, marker_radius + 2.0, 0.0, TAU, 16, category_color, 1.0)

func _world_rect(x: float, y: float, width: float, height: float) -> Rect2:
	return Rect2(_world_point(x, y), Vector2(width, height) * map_scale)

func _world_point(x: float, y: float) -> Vector2:
	return map_offset + Vector2((x - min_x) * map_scale, (y - min_y) * map_scale)

func _geometry_room(room_id: String) -> Dictionary:
	for room_variant: Variant in rooms:
		if room_variant is Dictionary and String(room_variant.get("id", "")) == room_id:
			return room_variant
	return {}
