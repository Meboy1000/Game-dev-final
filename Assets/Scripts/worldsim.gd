extends Node3D

signal object_entered_range(id: String, scene_path: String)
signal object_exited_range(id: String)
signal positions_updated(relative_positions: Dictionary)
signal loadthemap(mapstuff: Array)
signal the_ship_is_here(pos: Vector2)
signal collect(id: String)
@export var render_distance: float = 500.0
@export var dummyship: Node3D
# Simulated objects: { "asteroid_1": { "pos": Vector3(100, 0, -200), "scene": "res://asteroid.tscn" } }
var world_objects: Dictionary = {}
var active_ids: Array[String] = []
var dummy_ship_pos: Vector3 = Vector3.ZERO
var ship_velocity: Vector3 = Vector3.ZERO
var mapdata: Array = []

func _ready() -> void:
	
	for child in get_children():
		var name = child.name
		if name == "ship":
			continue
		else:
			if "scene" in child:
				print(child.scene)
				var data = {"pos": child.position, "scene": child.scene}
				world_objects[name] = data
				var mapd = {"position": Vector2(data.pos.x, data.pos.z), "type": child.type, "name": child.signame}
				mapdata.append(mapd)
				if child.type == "artifact":
					child.get_child(0)._on_body_entered.connect(artifact_collected)
	

func loaded() -> void:
	loadthemap.emit(mapdata)
	
func artifact_collected(_body: Node3D) -> void:
	remove_object(_body.name)
	collect.emit(_body.signame)

func _physics_process(delta: float) -> void:
	# 1. Move the dummy ship in world space
	dummy_ship_pos = dummyship.position
	the_ship_is_here.emit(Vector2(dummy_ship_pos.x, dummy_ship_pos.z))
	var relative_data: Dictionary = {}
	
	# 2. Check distances and calculate relative offsets
	for id in world_objects:
		var obj_pos: Vector3 = world_objects[id]["pos"]
		var offset: Vector3 = obj_pos - dummy_ship_pos
		var dist: float = offset.length()
		
		if dist <= render_distance:
			# Load if not currently visible
			if not active_ids.has(id):
				active_ids.append(id)
				object_entered_range.emit(id, world_objects[id]["scene"])
			
			# Store relative position for the visual scene
			relative_data[id] = offset
		else:
			# Unload if out of range
			if active_ids.has(id):
				active_ids.erase(id)
				object_exited_range.emit(id)
				
	# 3. Send updated coordinates to the visual scene
	positions_updated.emit(relative_data)
	
func remove_object(id):
	if id in world_objects:
		world_objects.erase(id)
		if active_ids.has(id):
			active_ids.erase(id)
			object_exited_range.emit(id)
	pass




	
	
