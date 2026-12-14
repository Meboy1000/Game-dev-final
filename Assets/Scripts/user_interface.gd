extends Control

var starting_game: bool = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Keep background video but mute its audio
	$VideoStreamPlayer.volume_db = -80.0
	$VideoStreamPlayer.play()

	# Background music
	$MenuMusic.process_mode = Node.PROCESS_MODE_ALWAYS
	$MenuMusic.bus = "Master"
	$MenuMusic.stream_paused = false
	$MenuMusic.volume_db = -10.0

	# Button sounds
	$ButtonClick.process_mode = Node.PROCESS_MODE_ALWAYS
	$ButtonClick.bus = "Master"
	$ButtonClick.stream_paused = false
	$ButtonClick.volume_db = -5.0

	await get_tree().create_timer(0.5).timeout

	$MenuMusic.play()

	$About.pressed.connect(play_click)
	$Options.pressed.connect(play_click)
	$Quit.pressed.connect(_on_quit_pressed)


func play_click() -> void:
	$ButtonClick.stop()
	$ButtonClick.play()


func _on_play_pressed() -> void:
	if starting_game:
		return

	starting_game = true
	play_click()

	await get_tree().create_timer(0.5).timeout
	
	get_tree().change_scene_to_file("res://Assets/Scenes/Main.tscn")


func _on_quit_pressed() -> void:
	play_click()

	await get_tree().create_timer(3.0).timeout
