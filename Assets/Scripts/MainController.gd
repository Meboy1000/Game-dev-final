extends Node


const WorldScene = preload("res://Assets/Scenes/worldsim.tscn")
const VisualScene = preload("res://Assets/Scenes/spacecraft_level.tscn")

func _ready() -> void:
	var world = WorldScene.instantiate()
	var visuals = VisualScene.instantiate()
	
	add_child(world)
	add_child(visuals)
	
	# Connect data flow from World -> Visuals
	world.object_entered_range.connect(visuals.spawn_object)
	world.object_exited_range.connect(visuals.despawn_object)
	world.positions_updated.connect(visuals.update_visual_positions)
	world.loadthemap.connect(visuals.loadtheboat)
	world.the_ship_is_here.connect(visuals.update_pos)
	world.collect.connect(visuals.collect_artifact)
	
	#visuals.collect_artifact.connect(world.remove_object)
	world.loaded()
	world.position = Vector3(0, -100, 0)
	world.hide()
	
