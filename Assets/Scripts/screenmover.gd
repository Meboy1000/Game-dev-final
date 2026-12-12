extends MeshInstance3D

@export var camera: Camera3D
@export var inputaction: String
var targpos
var targrot
var basepos 
var baserot
var looking = false
@export var movespeed: float = 10
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	basepos = position
	baserot = rotation
	targrot = baserot
	targpos = basepos


func _input(_event) -> void:
	if Input.is_action_just_pressed(inputaction):
		if looking:
			print("not looking at the map")
			targpos = basepos
			targrot = baserot
			looking = false
			Screenlocks.release_lock(self)
		else:
			if Screenlocks.request_lock(self):
				print("looking at the map")
				targpos = camera.position
				targpos.z -= 3
				targrot.y = 0
				looking = true

func _process(delta: float) -> void:
	position = position.lerp(targpos, movespeed * delta)
	rotation = rotation.lerp(targrot, movespeed * delta)
