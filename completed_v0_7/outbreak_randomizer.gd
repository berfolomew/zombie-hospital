extends RefCounted
class_name OutbreakRandomizer

const CHARACTER_WEIGHTS := {
	"surgeon": 6, "nurse_caregiver": 16, "paramedic_emt": 6, "pharmacist": 4,
	"engineer_maintenance": 8, "it_comms": 3, "security_police": 5,
	"administrator": 5, "lab_scientist": 5, "panicker": 9, "coward": 8,
	"protector": 7, "martyr": 3, "bystander_patient_visitor": 15
}

const EVENT_DEFS := [
	{"id":"patient_zero","name":"Patient zero","weight":8,"types":["surgeon","nurse_caregiver","paramedic_emt","pharmacist","bystander_patient_visitor"],"tags":["outbreak"],"effect":"origin_case"},
	{"id":"lockdown_ward","name":"Lockdown ward","weight":6,"types":["administrator","security_police"],"tags":["lockdown"],"effect":"access_restricted"},
	{"id":"failed_quarantine","name":"Failed quarantine","weight":5,"types":["administrator","surgeon","nurse_caregiver"],"tags":["outbreak","breach"],"effect":"quarantine_breach"},
	{"id":"panic_evacuation","name":"Panic evacuation","weight":8,"types":["panicker","coward"],"tags":["panic","movement"],"effect":"evacuation"},
	{"id":"interrupted_surgery","name":"Interrupted surgery","weight":7,"types":["surgeon"],"tags":["medical"],"effect":"procedure_interrupted"},
	{"id":"code_blue","name":"Code blue","weight":8,"types":["nurse_caregiver","paramedic_emt"],"tags":["medical","noise"],"effect":"emergency_response"},
	{"id":"dialysis_infusion","name":"Dialysis / infusion session","weight":6,"types":["nurse_caregiver"],"tags":["medical"],"effect":"treatment_interrupted"},
	{"id":"radiology_mid_scan","name":"Radiology mid-scan","weight":5,"types":["surgeon","nurse_caregiver","paramedic_emt"],"tags":["medical"],"effect":"scan_interrupted"},
	{"id":"staff_hideout","name":"Staff hideout","weight":6,"types":["coward","nurse_caregiver"],"tags":["hideout"],"effect":"characters_hidden"},
	{"id":"patient_hideout","name":"Patient hideout","weight":5,"types":["bystander_patient_visitor","coward"],"tags":["hideout"],"effect":"patients_hidden"},
	{"id":"last_stand","name":"Last stand","weight":5,"types":["martyr","protector","security_police"],"tags":["defense","noise"],"effect":"defensive_group"},
	{"id":"despair_aftermath","name":"Quiet aftermath","weight":2,"types":["martyr"],"tags":["quiet"],"effect":"abandoned_scene"},
	{"id":"trapped_escape_attempt","name":"Trapped escape attempt","weight":5,"types":["engineer_maintenance","panicker"],"tags":["movement"],"effect":"escape_attempt"},
	{"id":"feeding_frenzy","name":"Zombie-driven disturbance","weight":7,"types":["bystander_patient_visitor","nurse_caregiver","panicker","coward"],"tags":["zombie","noise"],"effect":"zombie_activity"},
	{"id":"herd_passed_through","name":"Herd passed through","weight":8,"types":[],"tags":["zombie","movement"],"effect":"herd_trace"},
	{"id":"nest","name":"Zombie nest","weight":4,"types":[],"tags":["zombie"],"effect":"occupied_by_zombies"},
	{"id":"shambler_stuck","name":"Shambler stuck","weight":4,"types":[],"tags":["zombie"],"effect":"obstructed_zombie"},
	{"id":"fire_suppressed","name":"Fire suppressed","weight":4,"types":["engineer_maintenance","security_police"],"tags":["environment"],"effect":"fire_suppressed"},
	{"id":"flooded","name":"Flooded","weight":5,"types":[],"tags":["environment","water"],"effect":"water_intrusion"},
	{"id":"power_failure","name":"Localized power failure","weight":5,"types":[],"tags":["environment","power"],"effect":"power_off"},
	{"id":"ceiling_collapse","name":"Ceiling collapse","weight":3,"types":[],"tags":["environment"],"effect":"ceiling_damage"},
	{"id":"contamination_spill","name":"Contamination spill","weight":4,"types":["lab_scientist"],"tags":["environment","contamination"],"effect":"contamination"},
	{"id":"untouched","name":"Untouched","weight":4,"types":[],"tags":["quiet"],"effect":"none"},
	{"id":"routine_interrupted","name":"Routine, interrupted","weight":10,"types":[],"tags":["mundane"],"effect":"minor_disruption"},
	{"id":"already_looted","name":"Already looted","weight":7,"types":["coward","security_police","bystander_patient_visitor"],"tags":["mundane"],"effect":"supplies_disturbed"}
]

const ROLE_TYPES := {
	"patient":["bystander_patient_visitor","coward","panicker","protector"],
	"clinical_staff":["surgeon","nurse_caregiver","paramedic_emt"],
	"nurse":["nurse_caregiver","paramedic_emt"],
	"scientist":["lab_scientist","it_comms"],
	"pharmacist":["pharmacist","nurse_caregiver"],
	"engineer":["engineer_maintenance","it_comms"],
	"administrator":["administrator","security_police"],
	"visitor":["bystander_patient_visitor","panicker","coward","protector"]
}

var rng := RandomNumberGenerator.new()

func generate(template_id: String, template_data: Dictionary, geometry: Dictionary, spawn_data: Dictionary, seed_value: int, progress_mutex: Mutex, progress: Dictionary) -> Dictionary:
	_set_progress(progress_mutex, progress, "Starting simulation", 0, 1)
	rng.seed = seed_value
	_set_progress(progress_mutex, progress, "Building room graph", 0, template_data.get("rooms", []).size())
	var rooms: Dictionary = {}
	var adjacency: Dictionary = {}
	var corridor_rooms: Dictionary = {}
	var room_graph_rooms: Array = template_data.get("rooms", [])
	_set_progress(progress_mutex, progress, "Building room graph: initializing rooms", 0, room_graph_rooms.size())
	var room_graph_room_index: int = 0
	for room_variant in room_graph_rooms:
		if room_variant is Dictionary:
			var room: Dictionary = room_variant
			var rid := String(room.get("room_id", ""))
			rooms[rid] = room
			adjacency[rid] = []
		room_graph_room_index += 1
		_set_progress(progress_mutex, progress, "Building room graph: registering rooms", room_graph_room_index, room_graph_rooms.size())
	var graph_doors: Array = geometry.get("doors", [])
	_set_progress(progress_mutex, progress, "Building room graph: processing doors", 0, graph_doors.size())
	for graph_door_index in range(graph_doors.size()):
		var door_variant: Variant = graph_doors[graph_door_index]
		var door_id := "record_%d" % (graph_door_index + 1)
		if door_variant is Dictionary:
			door_id = String(door_variant.get("id", door_id))
		_set_progress(progress_mutex, progress, "Building room graph: processing door %d/%d (%s)" % [graph_door_index + 1, graph_doors.size(), door_id], graph_door_index, graph_doors.size())
		if door_variant is Dictionary:
			var door: Dictionary = door_variant
			var room_a_variant: Variant = door.get("room_a", null)
			var room_b_variant: Variant = door.get("room_b", null)
			var a := String(room_a_variant) if room_a_variant is String else ""
			var b := String(room_b_variant) if room_b_variant is String else ""
			if rooms.has(a) and rooms.has(b) and a != b:
				_add_edge(adjacency, a, b)
			var corridor_variant: Variant = door.get("corridor_id", null)
			var corridor := String(corridor_variant) if corridor_variant is String else ""
			if rooms.has(a) and not corridor.is_empty():
				if not corridor_rooms.has(corridor):
					corridor_rooms[corridor] = []
				if not corridor_rooms[corridor].has(a):
					corridor_rooms[corridor].append(a)
		_set_progress(progress_mutex, progress, "Building room graph: processed door %d/%d (%s)" % [graph_door_index + 1, graph_doors.size(), door_id], graph_door_index + 1, graph_doors.size())
	var graph_connections: Array = geometry.get("connections", [])
	_set_progress(progress_mutex, progress, "Building room graph: processing connections", 0, graph_connections.size())
	var graph_connection_index: int = 0
	for connection_variant in graph_connections:
		if connection_variant is Dictionary:
			var connection: Dictionary = connection_variant
			var a := String(connection.get("room_id", ""))
			for b_variant in connection.get("connected_room_ids", []):
				var b := String(b_variant)
				if rooms.has(a) and rooms.has(b):
					_add_edge(adjacency, a, b)
		graph_connection_index += 1
		_set_progress(progress_mutex, progress, "Building room graph: processing connections", graph_connection_index, graph_connections.size())
	_set_progress(progress_mutex, progress, "Building room graph: linking corridor groups", 0, corridor_rooms.size())
	var graph_corridor_index: int = 0
	for corridor in corridor_rooms:
		var ids: Array = corridor_rooms[corridor]
		for i in range(ids.size()):
			for j in range(i + 1, ids.size()):
				_add_edge(adjacency, String(ids[i]), String(ids[j]))
		graph_corridor_index += 1
		_set_progress(progress_mutex, progress, "Building room graph: linking corridor groups", graph_corridor_index, corridor_rooms.size())
	_set_progress(progress_mutex, progress, "Building room graph: complete", rooms.size(), rooms.size())

	_set_progress(progress_mutex, progress, "Mapping corridor furnishings", 0, template_data.get("corridor_furnishings", []).size())
	var corridor_objects_by_room: Dictionary = {}
	for corridor_item_variant in template_data.get("corridor_furnishings", []):
		if not corridor_item_variant is Dictionary:
			continue
		var corridor_item: Dictionary = corridor_item_variant
		var world_position: Dictionary = corridor_item.get("world_position", {})
		var px := float(world_position.get("x", 0.0))
		var py := float(world_position.get("y", 0.0))
		var nearest_room := ""
		var nearest_distance := INF
		for geometry_room_variant in geometry.get("rooms", []):
			if not geometry_room_variant is Dictionary:
				continue
			var geometry_room: Dictionary = geometry_room_variant
			var center_x := float(geometry_room.get("x", 0.0)) + float(geometry_room.get("width", 0.0)) * 0.5
			var center_y := float(geometry_room.get("y", 0.0)) + float(geometry_room.get("height", 0.0)) * 0.5
			var distance := Vector2(px, py).distance_squared_to(Vector2(center_x, center_y))
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_room = String(geometry_room.get("id", ""))
		if rooms.has(nearest_room):
			if not corridor_objects_by_room.has(nearest_room):
				corridor_objects_by_room[nearest_room] = []
			corridor_objects_by_room[nearest_room].append(corridor_item)

	_set_progress(progress_mutex, progress, "Assigning character starting positions", 0, spawn_data.get("templates", {}).get(template_id, {}).get("characters", []).size())
	var slots: Array = spawn_data.get("templates", {}).get(template_id, {}).get("characters", [])
	var characters: Array = []
	var occupants_by_room: Dictionary = {}
	for slot_variant in slots:
		if not slot_variant is Dictionary:
			continue
		var slot: Dictionary = slot_variant
		var rid := String(slot.get("room_id", ""))
		if not rooms.has(rid):
			continue
		var role := String(slot.get("role_hint", "visitor"))
		var character_type := _choose_character_type(role)
		var character := {
			"id": String(slot.get("character_id", "character_%d" % characters.size())),
			"room_id": rid, "x": float(slot.get("x", 0.0)), "y": float(slot.get("y", 0.0)),
			"role_hint": role, "type": character_type, "state": "alive_uninfected"
		}
		characters.append(character)
		if not occupants_by_room.has(rid):
			occupants_by_room[rid] = []
		occupants_by_room[rid].append(character)

	_set_progress(progress_mutex, progress, "Characters placed", characters.size(), characters.size())
	var unvisited: Dictionary = {}
	for rid in rooms:
		unvisited[rid] = true
	var events: Array = []
	var room_states: Dictionary = {}
	var object_overlays: Dictionary = {}
	var roots: Array = []
	_set_progress(progress_mutex, progress, "Preparing propagation", 0, rooms.size())
	var processed_rooms: int = 0
	while not unvisited.is_empty():
		_set_progress(progress_mutex, progress, "Selecting next propagation root", processed_rooms, rooms.size())
		var candidates: Array = unvisited.keys()
		var root: String = String(candidates[rng.randi_range(0, candidates.size() - 1)])
		roots.append(root)
		var queue: Array = [root]
		var component_first := true
		while not queue.is_empty():
			var rid: String = String(queue.pop_front())
			if not unvisited.has(rid):
				continue
			var room: Dictionary = rooms[rid]
			var room_name := String(room.get("room_name", rid))
			_set_progress(progress_mutex, progress, "Resolving room: " + room_name + " (selecting event)", processed_rooms, rooms.size())
			unvisited.erase(rid)
			var selected: Dictionary
			if events.is_empty():
				selected = EVENT_DEFS[0].duplicate(true)
			else:
				selected = _choose_event(rid, occupants_by_room.get(rid, []), adjacency, room_states, component_first)
			component_first = false
			_set_progress(progress_mutex, progress, "Resolving room: " + room_name + " (applying character outcomes)", processed_rooms, rooms.size())
			var event_record := {
				"sequence": events.size() + 1, "room_id": rid,
				"room_name": room_name,
				"event_id": String(selected.id), "event_name": String(selected.name),
				"effect": String(selected.effect), "tags": selected.tags.duplicate(),
				"character_ids": [], "object_instance_ids": []
			}
			for character in occupants_by_room.get(rid, []):
				event_record.character_ids.append(character.id)
				_apply_character_fate(character, String(selected.id))
			_set_progress(progress_mutex, progress, "Resolving room: " + room_name + " (processing objects)", processed_rooms, rooms.size())
			var objects: Array = room.get("objects", []).duplicate()
			for corridor_object in corridor_objects_by_room.get(rid, []):
				objects.append(corridor_object)
			var change_count := 0
			if String(selected.effect) != "none" and not objects.is_empty():
				change_count = mini(objects.size(), rng.randi_range(1, mini(3, objects.size())))
			var pool: Array = objects.duplicate()
			for i in range(change_count):
				var index := rng.randi_range(0, pool.size() - 1)
				var item: Dictionary = pool.pop_at(index)
				var instance_id := String(item.get("instance_id", ""))
				if instance_id.is_empty():
					continue
				var overlay := {"event_id": String(selected.id), "state": String(selected.effect), "room_id": rid}
				object_overlays[instance_id] = overlay
				event_record.object_instance_ids.append(instance_id)
			room_states[rid] = {"event_id": String(selected.id), "tags": selected.tags.duplicate(), "effect": String(selected.effect)}
			events.append(event_record)
			processed_rooms += 1
			_set_progress(progress_mutex, progress, "Propagating room events", processed_rooms, rooms.size())
			var next_rooms: Array = adjacency.get(rid, []).duplicate()
			_shuffle_array(next_rooms)
			for next_variant in next_rooms:
				var next_id := String(next_variant)
				if unvisited.has(next_id) and not queue.has(next_id):
					queue.append(next_id)
	_set_progress(progress_mutex, progress, "Finalizing outbreak results", rooms.size(), rooms.size())
	var original_ids: Dictionary = {}
	for room in rooms.values():
		for item in room.get("objects", []):
			original_ids[String(item.get("instance_id", ""))] = true
	for corridor_item in template_data.get("corridor_furnishings", []):
		original_ids[String(corridor_item.get("instance_id", ""))] = true
	var result := {
		"schema": "zombie_hospital_outbreak_run_v1", "seed": seed_value,
		"template_id": template_id, "title": String(template_data.get("title", template_id)),
		"patient_zero_room_id": String(events[0].room_id) if not events.is_empty() else "",
		"component_roots": roots, "event_count": events.size(),
		"character_count": characters.size(), "characters": characters,
		"events": events, "room_states": room_states, "object_overlays": object_overlays,
		"baseline_object_instance_count": original_ids.size(),
		"random_map_generation": false, "random_object_spawning": false,
		"object_inventory_mutated": false,
		"notes": ["Object changes are non-destructive overlays keyed to existing instance IDs; baseline manifest is never edited.",
			"Coordinates are abstract map coordinates, not calibrated physical measurements.",
			"Infected characters do not become zombies immediately; infection progression is a separate future system."]
	}
	_set_progress(progress_mutex, progress, "Simulation complete", rooms.size(), rooms.size())
	return result


func _set_progress(progress_mutex: Mutex, progress: Dictionary, stage: String, current: int, total: int) -> void:
	progress_mutex.lock()
	progress["stage"] = stage
	progress["current"] = current
	progress["total"] = total
	progress_mutex.unlock()


func _shuffle_array(values: Array) -> void:
	for i in range(values.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temporary: Variant = values[i]
		values[i] = values[j]
		values[j] = temporary

func _add_edge(adjacency: Dictionary, a: String, b: String) -> void:
	if not adjacency[a].has(b):
		adjacency[a].append(b)
	if not adjacency[b].has(a):
		adjacency[b].append(a)

func _choose_character_type(role: String) -> String:
	var eligible: Array = ROLE_TYPES.get(role, ROLE_TYPES["visitor"])
	var total := 0
	for type_id in eligible:
		total += int(CHARACTER_WEIGHTS.get(type_id, 1))
	var roll := rng.randi_range(1, total)
	for type_id in eligible:
		roll -= int(CHARACTER_WEIGHTS.get(type_id, 1))
		if roll <= 0:
			return String(type_id)
	return String(eligible[0])

func _choose_event(room_id: String, occupants: Array, adjacency: Dictionary, room_states: Dictionary, component_first: bool) -> Dictionary:
	var present: Dictionary = {}
	for character in occupants:
		present[String(character.type)] = true
	var weighted: Array = []
	var total := 0.0
	for definition in EVENT_DEFS:
		if String(definition.id) == "patient_zero":
			continue
		var required: Array = definition.types
		var eligible := required.is_empty()
		for type_id in required:
			if present.has(String(type_id)):
				eligible = true
				break
		if not eligible:
			continue
		var weight := float(definition.weight)
		if component_first and String(definition.id) == "herd_passed_through":
			weight *= 1.25
		for neighbor in adjacency.get(room_id, []):
			if room_states.has(neighbor):
				var tags: Array = room_states[neighbor].get("tags", [])
				if tags.has("zombie") and definition.tags.has("zombie"):
					weight *= 1.5
				if tags.has("panic") and definition.tags.has("movement"):
					weight *= 1.25
				if tags.has("lockdown") and definition.tags.has("movement"):
					weight *= 0.5
				if tags.has("environment") and definition.tags.has("environment"):
					weight *= 1.25
		weighted.append({"definition": definition, "weight": weight})
		total += weight
	if weighted.is_empty() or total <= 0.0:
		return EVENT_DEFS[23].duplicate(true)
	var roll := rng.randf() * total
	for item in weighted:
		roll -= float(item.weight)
		if roll <= 0.0:
			return item.definition.duplicate(true)
	return weighted.back().definition.duplicate(true)

func _apply_character_fate(character: Dictionary, event_id: String) -> void:
	var roll := rng.randf()
	var zombie_event := event_id in ["feeding_frenzy", "herd_passed_through", "nest", "shambler_stuck"]
	var protected := event_id in ["staff_hideout", "patient_hideout", "last_stand"]
	if zombie_event:
		character.state = "infected" if roll < 0.5 else ("victim" if roll < 0.75 else ("escaped" if roll < 0.9 else "alive_uninfected"))
	elif protected:
		character.state = "infected" if roll < 0.1 else ("victim" if roll < 0.15 else ("escaped" if roll < 0.3 else "alive_uninfected"))
	elif event_id in ["patient_zero", "failed_quarantine", "panic_evacuation", "code_blue"]:
		character.state = "infected" if roll < 0.35 else ("victim" if roll < 0.6 else ("escaped" if roll < 0.8 else "alive_uninfected"))
	else:
		character.state = "infected" if roll < 0.1 else ("victim" if roll < 0.15 else ("escaped" if roll < 0.3 else "alive_uninfected"))
