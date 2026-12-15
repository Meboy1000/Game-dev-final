extends Node3D


signal localpos(pos: Vector2)
signal loadposition(id: String, position: Vector2)
signal load_radio(world: Dictionary)
# Keeps track of spawned visual nodes: { "asteroid_1": Node3D }
var spawned_visuals: Dictionary = {}
var mapscene
var radioscene
var events

@export var stationpath: String
@export var signalpath: String
@export var artifactpath: String

func _ready() -> void:
	#mapscene = get_child(-2).get_child(0)
	#radioscene = get_child(-1).get_child(0)
	mapscene = $SubViewport/MapUi
	radioscene = $SubViewport2/Radio
	events = $HorrorEvents
	localpos.connect(mapscene.updateship)
	localpos.connect(radioscene.update_distances)
	loadposition.connect(mapscene.loadpositions)
	load_radio.connect(radioscene.load_positions)
	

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

func update_pos(pos : Vector2):
	localpos.emit(pos)

func loadtheboat(mapdata: Array) -> void:
	print("loadingtheboat")
	var dict = {}
	for sig in mapdata:
		dict[sig.name] = {"position": sig.position, "enabled": true, "type": sig.type}
		if sig.type == "station":
			loadposition.emit(stationpath, sig.position, sig.name, sig.name)
		elif sig.type == "signal":
			loadposition.emit(signalpath, sig.position, sig.name, sig.name)
		elif sig.type == "artifact":
			loadposition.emit(artifactpath, sig.position, sig.name)
	load_radio.emit(dict)

func collect_artifact(name: String) -> void:
	mapscene.remove(name)
	events.collected()

func _on_learn_pressed() -> void:
	pass # Replace with function body.
