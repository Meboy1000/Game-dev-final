extends CanvasLayer

var artifact_voices = [
	"event1.mp3",
	"event2.mp3",
	"event3new.mp3",
	"event4.mp3",
	"event5new.mp3",
	"event6.mp3",
	"event7new.mp3",
	"event8.mp3",
	"event9.mp3"
]

var artifact_messages = [
	"Artifact recovered successfully. Proceed to the next designated location.",
	"Recovery confirmed. Your performance is within expected parameters.",
	"Minor acoustic disturbances are normal during recovery operations. Please continue.",
	"Unauthorized transmission intercepted. Disregard its contents. Your mission remains unchanged.",
	"No external lifeforms detected. Visual disturbances may be a result of prolonged isolation.",
	"Unrecognized signals detected. Proceed only to authorized recovery locations.",
	"Minor structural disturbances detected. Do not attempt to investigate their source. Under no circumstances should you dispose of the recovered artifacts.",
	"Occupancy scan complete. One occupant detected. Two occupants detected. One occupant detected. Please disregard the previous reading.",
	"RCritical system failures detected. Return authorization remains unavailable. One artifact remains. Recovery must be completed regardless of spacecraft condition.",
    "All ten artifacts have been successfully recovered. Thank you for your cooperation. Please remain seated."
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	$ObjectivePanel.hide()
	$BriefingPanel.hide()
	$AssistantPanel.hide()
	style_ending_panel()
	$EndingPanel.hide()

func start_mission() -> void:
	show()
	$ObjectivePanel.hide()
	$BriefingPanel.show()

	update_progress(0)

	var duration = play_assistant_voice("missionBriefing.mp3")

	$BriefingTimer.start(maxf(15.0, duration + 0.5))

func update_progress(count: int) -> void:
	var box = $ObjectivePanel/DialogueBox

	box.get_node("ArtifactCount").text = "%02d / 10" % count
	box.get_node("ArtifactProgress").value = count

	var color = Color("#B4FF40")
	var status = "RECOVERY MISSION ACTIVE"
	var objective = "Recover unidentified artifacts"
	var return_status = "RETURN AUTHORIZATION: PENDING"

	if count >= 5:
		color = Color("#D4B45C")
		status = "SIGNAL UNSTABLE"

	if count >= 7:
		color = Color("#FF963F")
		status = "SYSTEM DETERIORATING"
		return_status = "MISSION TERMINATION UNAVAILABLE"

	if count >= 9:
		color = Color("#EF6464")
		status = "COMPLETION REQUIRED"
		objective = "Recover the remaining artifact"
		return_status = "YOU CANNOT RETURN WITHOUT IT"

	if count == 10:
		status = "CLASSIFIED PROTOCOL COMPLETE"
		objective = "RECONSTRUCTION COMPLETE"
		return_status = "RETURN AUTHORIZATION: DENIED"

	box.get_node("missionStatus").text = status
	box.get_node("ObjectiveTest").text = objective
	box.get_node("returnStatus").text = return_status

	for node_name in [
		"missionStatus",
		"ArtifactCount",
		"returnStatus"
	]:
		box.get_node(node_name).add_theme_color_override("font_color", color)

	var bar = box.get_node("ArtifactProgress")
	var fill = bar.get_theme_stylebox("fill").duplicate()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)

func _on_briefing_timer_timeout() -> void:
	$BriefingPanel.hide()
	$ObjectivePanel.show()
	
func show_artifact_message(count: int) -> void:
	if count < 1 or count > 10:
		return

	var box = $AssistantPanel/DialogueBox
	var color = Color("#B4FF40")
	var status = "SIGNAL ONLINE"
	var title = "RECOVERY CONFIRMED"

	if count >= 5:
		color = Color("#D4B45C")
		status = "SIGNAL UNSTABLE"

	if count >= 7:
		color = Color("#FF963F")
		status = "CONNECTION DETERIORATING"

	if count >= 9:
		color = Color("#EF6464")
		status = "CRITICAL SYSTEM ERROR"
		title = "COMPLETION REQUIRED"

	if count == 10:
		status = "SIGNAL LOST"
		title = "RECONSTRUCTION COMPLETE"

	box.get_node("DialogueText").text = artifact_messages[count - 1]
	box.get_node("ArtifactCount").text = "ARTIFACT %02d / 10" % count
	box.get_node("Title").text = title
	box.get_node("SignalStatus").text = status

	for node_name in [
		"Title",
		"SignalStatus",
		"AssistantName",
		"ArtifactCount"
	]:
		$AssistantPanel.show()

	var duration = 0.0

	if count >= 1 and count <= artifact_voices.size():
		duration = play_assistant_voice(artifact_voices[count - 1])

	$AssistantTimer.start(maxf(8.0, duration + 0.5))

func _on_assistant_timer_timeout() -> void:
	$AssistantPanel.hide()
	print("Assistant panel closed")

func style_ending_panel() -> void:
	var box = $EndingPanel/DialogueBox
	var red = Color("#EF6464")
	var gray = Color("#929292")

	for node_name in [
		"lines",
		"lines2",
		"reconstructionTitle",
		"finalMissionTop",
		"TextRight"
	]:
		box.get_node(node_name).add_theme_color_override("font_color", red)

	box.get_node("TextLeft").add_theme_color_override("font_color", gray)
	box.get_node("cooperation").add_theme_color_override("font_color", gray)

	var button = box.get_node("Return")

	button.add_theme_color_override("font_color", red)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", red)

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#080808")
	panel_style.border_color = red
	panel_style.set_border_width_all(2)

	box.add_theme_stylebox_override("panel", panel_style)

	var button_style = StyleBoxFlat.new()
	button_style.bg_color = Color("#160808")
	button_style.border_color = red
	button_style.set_border_width_all(2)

	button.add_theme_stylebox_override("normal", button_style)
	button.add_theme_stylebox_override("hover", button_style)
	button.add_theme_stylebox_override("pressed", button_style)

	$EndingPanel/Background.color = Color.BLACK
	
func show_final_message(
	title: String,
	status: String,
	message: String,
	color: Color,
	duration: float,
	voice_file: String = ""
) -> float:
	var box = $AssistantPanel/DialogueBox

	box.get_node("Title").text = title
	box.get_node("SignalStatus").text = status
	box.get_node("DialogueText").text = message
	box.get_node("ArtifactCount").text = "ARTIFACT 10 / 10"

	for node_name in [
		"Title",
		"SignalStatus",
		"AssistantName",
		"ArtifactCount"
	]:
		box.get_node(node_name).add_theme_color_override(
			"font_color", color
		)

	if voice_file != "":
		var voice_duration = play_assistant_voice(voice_file)
		duration = maxf(duration, voice_duration + 0.5)

	$AssistantPanel.show()
	$AssistantTimer.start(duration)

	return duration
	
func _on_return_pressed() -> void:
	get_tree().change_scene_to_file("res://Assets/Scenes/User_Interface.tscn")

func play_assistant_voice(file_name: String) -> float:
	$AssistantVoice.stop()

	if file_name == "":
		return 0.0

	var path = "res://Assets/Music/AssistantVoices/" + file_name

	if not ResourceLoader.exists(path):
		print("Missing voice recording: ", path)
		return 0.0

	$AssistantVoice.stream = load(path)
	$AssistantVoice.volume_db = -3.0
	$AssistantVoice.play()

	return $AssistantVoice.stream.get_length()
