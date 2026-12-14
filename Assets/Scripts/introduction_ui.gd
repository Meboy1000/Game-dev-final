extends CanvasLayer

var tutorial_step = 0
var mouse_movement = 0.0
var map_dragging = false
var drag_distance = 0.0
var arrows_pressed: Array = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var bus_index = AudioServer.get_bus_index("Assistant")
	if bus_index != -1:
		var distortion = AudioServer.get_bus_effect(bus_index, 0) as AudioEffectDistortion
		if distortion != null:
			distortion.drive = 0.0
	#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_begin_pressed() -> void:
	$AssistantVoice.stop()
	$VoiceTimer.stop()
	$TutorialUI.hide()
	$"../MissionUI".start_mission()
	hide() 


func _on_assistant_voice_finished() -> void:
	$VoiceTimer.start()
	$StaticSound.stop()


func _on_voice_timer_timeout() -> void:
	$AssistantVoice.pitch_scale = maxf(0.65, $AssistantVoice.pitch_scale - 0.08)
	var bus_index = AudioServer.get_bus_index("Assistant") 
	if bus_index != -1:
		var distortion = AudioServer.get_bus_effect(bus_index, 0) as AudioEffectDistortion
		if distortion != null:
			distortion.drive = minf(distortion.drive + 0.15, 0.75)
	$AssistantVoice.play()
	$StaticSound.volume_db = minf($StaticSound.volume_db  + 15.0, -12.0)
	$StaticSound.play()
	


func _on_learn_pressed() -> void:
	print("Learn pressed")
	$VoiceTimer.stop()
	$AssistantVoice.stop()
	if has_node("StaticSound"): $StaticSound.stop()
	$IntroPanel.hide()
	$TutorialUI.show()
	$TutorialUI/LookAroundPanel.show()
	print("Tutorial opened")
	tutorial_step = 1
	mouse_movement = 0.0
	
func _input(event: InputEvent) -> void:
	if tutorial_step == 1:
		if event is InputEventMouseMotion:
			mouse_movement += event.relative.length()
			if mouse_movement > 400:
				$TutorialUI/LookAroundPanel.hide()
				$TutorialUI/MapPanel.show()
				tutorial_step = 2
	elif tutorial_step == 2:
		if event is InputEventKey:
			if event.pressed and not event.echo:
				if event.keycode == KEY_M:
					$TutorialUI/MapPanel.hide()
					$TutorialUI/MapInteractionPanel.show()
					tutorial_step = 3
	elif tutorial_step == 4:
		if event is InputEventKey:
			if event.pressed and not event.echo:
				if event.keycode == KEY_M:
					$TutorialUI/CloseMapPanel.hide()
					$TutorialUI/StationInfoPanel.show()
					tutorial_step = 5
	elif tutorial_step == 5:
		if event is InputEventKey:
			if event.pressed and not event.echo:
				if event.keycode == KEY_R:
					$TutorialUI/StationInfoPanel.hide()
					$TutorialUI/CloseStationInfoPanel.show()
					tutorial_step = 6
	elif tutorial_step == 6:
		if event is InputEventKey:
			if event.pressed and not event.echo:
				if event.keycode == KEY_R:
					$TutorialUI/CloseStationInfoPanel.hide()
					$TutorialUI/SpacecraftNavigation.show()
					tutorial_step = 7
	elif tutorial_step == 7:
		if event is InputEventKey:
			if event.pressed and not event.echo:
				if event.keycode in [KEY_UP, KEY_DOWN, KEY_RIGHT, KEY_LEFT]:
					if event.keycode not in arrows_pressed:
						arrows_pressed.append(event.keycode)
					if arrows_pressed.size() == 4:
						$TutorialUI/SpacecraftNavigation.hide()
						$TutorialUI/TutorialComplete.show()
						tutorial_step = 8
				
func _on_circle_created(radius: float) -> void:
	print("Radius recieved: ", radius)
	print("Tutorial setp: ", tutorial_step)
	if tutorial_step == 3:
		if radius >= 220 and radius <= 250:
			$TutorialUI/MapInteractionPanel.hide()
			$TutorialUI/CloseMapPanel.show()
			tutorial_step = 4


func _on_map_ui_circle_created(radius: float) -> void:
	_on_circle_created(radius)


func _on_tutorial_complete_pressed() -> void:
	$TutorialUI.hide()
	tutorial_step = 0
	$"../MissionUI".start_mission()
	hide()
	


func _on_skip_tut_pressed() -> void:
	$TutorialUI.hide()
	tutorial_step = 0
	$"../MissionUI".start_mission()
	hide()
