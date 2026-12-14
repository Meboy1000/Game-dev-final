extends CanvasLayer

var previous_mouse_mode = Input.MOUSE_MODE_VISIBLE
var leaving: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("pause_menu")

	$PausePanel.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE:
				toggle_pause()
				get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	if leaving:
		return

	if $PausePanel.visible:
		_on_resume_pressed()
	else:
		previous_mouse_mode = Input.mouse_mode

		$PausePanel.show()
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

		play_click()


func play_click() -> void:
	if has_node("ButtonClick"):
		$ButtonClick.stop()
		$ButtonClick.play()


func _on_resume_pressed() -> void:
	if leaving:
		return

	play_click()

	$PausePanel.hide()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse_mode


func _on_return_pressed() -> void:
	if leaving:
		return

	leaving = true
	play_click()

	await get_tree().create_timer(0.3).timeout

	get_tree().paused = false
	get_tree().change_scene_to_file("res://Assets/Scenes/User_Interface.tscn")


func _on_quit_pressed() -> void:
	if leaving:
		return

	leaving = true
	play_click()

	await get_tree().create_timer(0.3).timeout

	get_tree().quit()
