extends Node3D

signal collect_artifact(id: String)
# Keeps track of spawned visual nodes: { "asteroid_1": Node3D }
var spawned_visuals: Dictionary = {}

func spawn_object(id: String, scene_path: String) -> void:
	print("Spawning: " + id)
	print(scene_path)
	if spawned_visuals.has(id):
		return
	var visual_instance = load(scene_path).instantiate()
	add_child(visual_instance)
	spawned_visuals[id] = visual_instance

func despawn_object(id: String) -> void:
	if spawned_visuals.has(id):
		spawned_visuals[id].queue_free()
		spawned_visuals.erase(id)

func update_visual_positions(relative_positions: Dictionary) -> void:
	for id in relative_positions:
		if spawned_visuals.has(id):
			spawned_visuals[id].position = relative_positions[id]
