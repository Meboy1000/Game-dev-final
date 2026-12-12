extends Control

var selecter
var distances: Array = []
var selected: Array = []
var display
# dictionary of format {"Station A": {"position": Vector2, "enabled": Bool}}
var signalPositions: Dictionary = {}
var shipPos: Vector2

func _ready() -> void:
	selecter = get_child(1).get_child(0).get_child(0).get_child(0)
	distances = get_child(1).get_child(0).get_child(-1).get_child(-1).get_children()
	display = get_child(1).get_child(0).get_child(-1).get_child(0)
	
	selecter.chng_station.connect(change_distances)
	
func load_positions(world: Dictionary):
	signalPositions = world
	for sig in world.keys():
		if world[sig].type in ["station", "signal"]:
			selecter.add_button(sig)


func change_distances(id: String):
	var info = distances.pop_front()
	info.get_child(0).text = id
	distances.push_back(info)
	update_distances(shipPos)


func update_distances(pos: Vector2):
	shipPos = pos
	for disp in distances:
		var id = disp.get_child(0).text
		if not id in signalPositions: 
			return
		var pos2 = signalPositions[id]["position"]
		var distance = pos.distance_to(pos2)
		disp.get_child(1).text = "%.2f" % distance

#func _input(event: InputEvent) -> void:
#	if event is InputEventMouseButton:
#		print(event)
