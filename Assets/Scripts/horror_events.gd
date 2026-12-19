extends Node

var persistent_flicker = false
var normal_light_energy: float = 1.
var persistent_outages: bool = false
var damaged_light_energy: float = 1.0
var critical_failure_active: bool = false
var fog_tween: Tween
var internal_presence_active: bool = false
var shake_active: bool = false
var vibration_active: bool = false

const DEBUGTOGGLE = false

func trigger_event(count: int) -> void:
	if count not in [3, 4, 5, 7, 9, 10]:
		$"../MissionUI".show_artifact_message(count)
	match count:
		1, 2: 
			pass
		3:
			event_knocking()
		4:
			event_transmission()
		5:
			event_shadow()
		6:
			event_false_signals()
		7:
			event_flickering()
		8:
			event_internal_presence()
		9:
			event_system_failure()
		10:
			event_final_breakdown()
			
func event_knocking() -> void:
	await get_tree().create_timer(3.0, false).timeout

	var music = $"../BackgroundMusic"
	var original_volume = music.volume_db

	var fade = create_tween()
	fade.tween_property(music, "volume_db", -35.0, 2.0)
	await fade.finished

	var knocks = [$KnockingLeft, $KnockingRight]

	for i in range(randi_range(2, 4)):
		knocks.append(knocks.pick_random())

	knocks.shuffle()

	for sound in knocks:
		await get_tree().create_timer(randf_range(2.0, 6.0), false).timeout

		sound.stop()
		sound.pitch_scale = randf_range(0.9, 1.1)
		sound.play()

		print("Playing: ", sound.name)

	await get_tree().create_timer(4.0, false).timeout

	$"../MissionUI".show_artifact_message(3)

	await get_tree().create_timer(8.0, false).timeout

	var restore = create_tween()
	restore.tween_property(music, "volume_db", original_volume, 2.0)
	
func event_transmission() -> void:
	await get_tree().create_timer(3.0, false).timeout

	var music = $"../BackgroundMusic"
	var original_volume = music.volume_db

	var fade = create_tween()
	fade.tween_property(music, "volume_db", -35.0, 2.0)
	await fade.finished

	$RadioStatic.volume_db = -1.0
	$RadioStatic.play()

	await get_tree().create_timer(2.0, false).timeout

	$RadioStatic.volume_db = -6.0
	$UnknownVoice.volume_db = -15.0
	$UnknownVoice.play()

	var duration = $UnknownVoice.stream.get_length()
	await get_tree().create_timer(maxf(0.0, duration - 3.0), false).timeout

	$UnknownVoice.stop()
	$RadioStatic.stop()

	$RadioStatic.volume_db = 0.0
	$RadioStatic.play()

	await get_tree().create_timer(3.0, false).timeout

	$RadioStatic.stop()

	await get_tree().create_timer(1.0, false).timeout

	$"../MissionUI".show_artifact_message(4)

	await get_tree().create_timer(4.0, false).timeout

	var restore = create_tween()
	restore.tween_property(music, "volume_db", original_volume, 1.0)
	
func event_shadow() -> void:
	await get_tree().create_timer(3.0, false).timeout

	var figure = $ExternalFigure
	var blackout = $HorrorOverlay/Blackout
	var music = $"../BackgroundMusic"
	var original_volume = music.volume_db

	var fade = create_tween()
	fade.tween_property(music, "volume_db", -35.0, 2.0)
	await fade.finished

	$ExternalFigure/ScrapingSound.play()

	await get_tree().create_timer(3.0, false).timeout

	var positions = [
		$LegsPosition,
		$TorsoPosition,
		$HeadPosition
	]

	var durations = [0.3, 0.2, 0.1]

	for i in range(positions.size()):
		blackout.show()

		$RadioStatic.volume_db = -2.0
		$RadioStatic.play()

		figure.global_position = positions[i].global_position
		figure.show()

		await get_tree().create_timer(0.1, false).timeout

		blackout.hide()
		$RadioStatic.stop()

		await get_tree().create_timer(durations[i], false).timeout

	blackout.show()
	$RadioStatic.play()

	figure.hide()
	$ExternalFigure/ScrapingSound.stop()

	await get_tree().create_timer(0.4, false).timeout

	blackout.hide()
	$RadioStatic.stop()

	await get_tree().create_timer(3.0, false).timeout

	$"../MissionUI".show_artifact_message(5)

	await get_tree().create_timer(8.0, false).timeout

	var restore = create_tween()
	restore.tween_property(music, "volume_db", original_volume, 2.0)
	
func event_false_signals() -> void:
	print("False Signals")
	
func event_flickering() -> void:
	await get_tree().create_timer(3.0, false).timeout

	var music = $"../BackgroundMusic"
	var light = $"../spacecraft/OmniLight3D"

	var original_volume = music.volume_db
	normal_light_energy = light.light_energy

	var fade = create_tween()
	fade.tween_property(music, "volume_db", -35.0, 2.0)
	await fade.finished

	$PowerStatic.volume_db = -28.0
	$PowerStatic.play()

	for i in range(6):
		play_aggressive_knock()

		light.light_energy = normal_light_energy * 0.15

		await get_tree().create_timer(randf_range(0.4, 0.8), false).timeout

		light.light_energy = normal_light_energy

		await get_tree().create_timer(randf_range(1.0, 2.5), false).timeout

	await get_tree().create_timer(3.0, false).timeout

	$"../MissionUI".show_artifact_message(7)

	while $"../MissionUI/AssistantPanel".visible:
		await get_tree().create_timer(0.1, false).timeout

	$PowerStatic.volume_db = -15.0

	ambient_flickering()

	var restore = create_tween()
	restore.tween_property(music, "volume_db", original_volume, 2.0)
	
func event_internal_presence() -> void:
	var light = $"../spacecraft/OmniLight3D"
	var music = $"../BackgroundMusic"

	persistent_flicker = false
	internal_presence_active = true

	$KnockingLeft.stop()
	$KnockingRight.stop()

	clear_breathing_fog()

	light.light_energy = normal_light_energy
	damaged_light_energy = normal_light_energy * 0.4

	var fade = create_tween()
	fade.tween_property(music, "volume_db", -80.0, 2.0)
	await fade.finished

	if not internal_presence_active:
		return

	music.stop()

	var outages = randi_range(3, 5)

	for i in range(outages):
		if not internal_presence_active:
			return

		$PowerStatic.volume_db = -12.0

		if not $PowerStatic.playing:
			$PowerStatic.play()

		await internal_sounds(randf_range(3.0, 7.0))

		if not internal_presence_active:
			return

		$Footsteps.stop()
		$Breathing.stop()
		clear_breathing_fog()

		$PowerDown.play()

		await get_tree().create_timer(0.8, false).timeout

		if not internal_presence_active:
			return

		$PowerDown.stop()
		$PowerStatic.stop()
		light.light_energy = 0.0

		await get_tree().create_timer(randf_range(2.0, 6.0), false).timeout

		if not internal_presence_active:
			return

		$PowerUp.play()
		light.light_energy = damaged_light_energy

		$PowerStatic.play()

		await get_tree().create_timer(1.0, false).timeout

		if not internal_presence_active:
			return

		$PowerUp.stop()

	$"../MissionUI".show_artifact_message(8)

	while $"../MissionUI/AssistantPanel".visible:
		await get_tree().create_timer(0.1, false).timeout

		if not internal_presence_active:
			return

	persistent_outages = true
	ambient_power_outages()
	
func event_system_failure() -> void:
	internal_presence_active = false
	persistent_outages = false
	persistent_flicker = false

	clear_breathing_fog()

	$PowerDown.stop()
	$PowerUp.stop()
	$PowerStatic.stop()
	$Footsteps.stop()
	$Breathing.stop()
	$KnockingLeft.stop()
	$KnockingRight.stop()
	$"../BackgroundMusic".stop()

	var light = $"../spacecraft/OmniLight3D"
	var emergency = $"../spacecraft/EmergencyLight"

	light.light_energy = 0.0

	await get_tree().create_timer(2.0, false).timeout

	emergency.show()
	emergency.light_energy = 0.8

	$EmergencyAlarm.volume_db = -10.0
	$EmergencyAlarm.play()

	$RobotNoise.volume_db = -8.0
	$RobotNoise.play()

	$PowerStatic.volume_db = -20.0
	$PowerStatic.play()

	critical_failure_active = true

	critical_impacts()
	emergency_light_pulse()
	camera_vibration()

	await get_tree().create_timer(8.0, false).timeout

	if critical_failure_active:
		$"../MissionUI".show_artifact_message(9)
	
func event_final_breakdown() -> void:
	vibration_active = false
	shake_active = false
	var light = $"../spacecraft/OmniLight3D"
	var emergency = $"../spacecraft/EmergencyLight"
	var ui = $"../MissionUI"
	var blackout = $HorrorOverlay/Blackout

	# Intensify the chaos
	$EmergencyAlarm.volume_db = -5.0
	$RobotNoise.volume_db = -4.0
	$PowerStatic.volume_db = -10.0

	await get_tree().create_timer(3.0, false).timeout

	# Stop previous events
	critical_failure_active = false
	persistent_outages = false
	persistent_flicker = false

	$EmergencyAlarm.stop()
	$RobotNoise.stop()
	$PowerStatic.stop()
	$HeavyImpact1.stop()
	$HeavyImpact2.stop()
	$Footsteps.stop()
	$Breathing.stop()
	$KnockingLeft.stop()
	$KnockingRight.stop()
	$PowerDown.stop()
	$PowerUp.stop()
	$RadioStatic.stop()
	$"../BackgroundMusic".stop()

	# Complete power failure
	emergency.hide()
	light.light_energy = 0.0

	await get_tree().create_timer(5.0, false).timeout

	# Normal lighting slowly returns
	var recovery = create_tween()

	recovery.tween_property(
		light,
		"light_energy",
		normal_light_energy,
		3.0
	)

	await recovery.finished

	# First message: false relief
	var first_duration = ui.show_final_message(
		"MISSION COMPLETE",
		"SIGNAL RESTORED",
		"All ten artifacts have been successfully recovered. Thank you for your cooperation, pilot. Please remain seated.",
		Color("#B4FF40"),
		8.0,
		"event10.1.mp3"
	)

	await get_tree().create_timer(first_duration + 3.0, false).timeout
	# Second message: reveal
	var second_duration = ui.show_final_message(
		"RECONSTRUCTION COMPLETE",
		"PROTOCOL OVERRIDE",
		"All required components have been assembled. Containment is no longer necessary. Return authorization denied.",
		Color("#EF6464"),
		8.0,
		"event10.2.mp3"
	)

	await get_tree().create_timer(second_duration, false).timeout

	# Breathing returns
	randomize_sound_position($Breathing)

	$Breathing.volume_db = -3.0
	$Breathing.pitch_scale = 0.8
	$Breathing.play()

	await get_tree().create_timer(5.0, false).timeout

	# Final message
	var final_duration = ui.show_final_message(
		"TRANSMISSION RECEIVED",
		"UNKNOWN SOURCE",
		"Thank you for bringing us home.",
		Color("#EF6464"),
		5.0,
		"event10.3.mp3"
	)

	await get_tree().create_timer(final_duration, false).timeout

	# FINAL CREATURE EVENT WILL GO HERE

	$Breathing.stop()
	blackout.show()

	await get_tree().create_timer(4.0, false).timeout

	# Ending report
	ui.get_node("ObjectivePanel").hide()
	ui.get_node("AssistantPanel").hide()
	ui.get_node("EndingPanel").show()

	blackout.hide()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

var test_count = 0

func collected() -> void:
	test_count += 1
	$"../MissionUI".update_progress(test_count)
	trigger_event(test_count)
func _input(event: InputEvent) -> void:
	if not DEBUGTOGGLE:
		pass
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_K:
				if test_count < 10:
					test_count += 1
					$"../MissionUI".update_progress(test_count)
					trigger_event(test_count)
					
#These are not seperate events just helpers for them'
func ambient_flickering() -> void:
	var light = $"../spacecraft/OmniLight3D"

	persistent_flicker = true

	while persistent_flicker:
		await get_tree().create_timer(randf_range(3.0, 8.0), false).timeout

		if not persistent_flicker:
			return

		if randf() < 0.4:
			play_aggressive_knock()

			light.light_energy = normal_light_energy * 0.15

			await get_tree().create_timer(randf_range(0.4, 0.8), false).timeout

		else:
			light.light_energy = normal_light_energy * randf_range(0.55, 0.8)

			await get_tree().create_timer(randf_range(0.3, 0.6), false).timeout

		if not persistent_flicker:
			return

		light.light_energy = normal_light_energy

func internal_sounds(duration: float) -> void:
	var elapsed = 0.0

	while elapsed < duration and internal_presence_active:
		var delay = randf_range(0.5, 2.0)
		delay = minf(delay, duration - elapsed)

		await get_tree().create_timer(delay, false).timeout

		elapsed += delay

		if elapsed >= duration or not internal_presence_active:
			return

		var sound = [$Footsteps, $Breathing].pick_random()
		if sound.playing:
			continue
		sound.stop()
		randomize_sound_position(sound)

		if sound == $Footsteps:
			sound.volume_db = randf_range(-8.0, -2.0)
		else:
			sound.volume_db = randf_range(-5.0, 0.0)

		if sound == $Breathing:
			sound.pitch_scale = randf_range(0.7, 0.9)
		else:
			sound.pitch_scale = randf_range(0.85, 1.1)
		sound.play()

		if sound == $Breathing:
			breathing_fog()
			
		
func randomize_sound_position(sound: AudioStreamPlayer3D) -> void:
	var camera = get_viewport().get_camera_3d()

	if camera == null:
		return

	var angle = randf_range(0.0, TAU)
	var distance = randf_range(0.5, 2.0)

	var offset = Vector3(
		cos(angle) * distance,
		randf_range(-0.5, 0.5),
		sin(angle) * distance
	)

	sound.global_position = camera.global_position + offset

func ambient_power_outages() -> void:
	var light = $"../spacecraft/OmniLight3D"

	while persistent_outages and internal_presence_active:
		light.light_energy = damaged_light_energy

		$PowerStatic.volume_db = -18.0

		if not $PowerStatic.playing:
			$PowerStatic.play()

		await internal_sounds(randf_range(5.0, 12.0))

		if not persistent_outages or not internal_presence_active:
			return

		$Footsteps.stop()
		$Breathing.stop()
		clear_breathing_fog()

		$PowerDown.play()

		await get_tree().create_timer(0.8, false).timeout

		if not persistent_outages or not internal_presence_active:
			return

		$PowerDown.stop()
		$PowerStatic.stop()
		light.light_energy = 0.0

		await get_tree().create_timer(randf_range(2.0, 5.0), false).timeout

		if not persistent_outages or not internal_presence_active:
			return

		$PowerUp.play()
		light.light_energy = damaged_light_energy
		$PowerStatic.play()

		await get_tree().create_timer(1.0, false).timeout

		if not persistent_outages or not internal_presence_active:
			return

		$PowerUp.stop()

func critical_impacts() -> void:
	while critical_failure_active:
		await get_tree().create_timer(randf_range(6.0, 12.0), false).timeout

		if not critical_failure_active:
			return

		var sound = [$HeavyImpact1, $HeavyImpact2].pick_random()

		randomize_sound_position(sound)

		sound.volume_db = randf_range(-5.0, -1.0)
		sound.pitch_scale = randf_range(0.85, 1.05)
		sound.play()

		camera_shake(randf_range(0.07, 0.12), 1.0)

		await sound.finished

func emergency_light_pulse() -> void:
	var light = $"../spacecraft/EmergencyLight"

	while critical_failure_active:
		var dim = create_tween()

		dim.tween_property(
			light,
			"light_energy",
			randf_range(0.15, 0.35),
			randf_range(0.8, 1.5)
		)

		await dim.finished

		if not critical_failure_active:
			return

		var bright = create_tween()

		bright.tween_property(
			light,
			"light_energy",
			randf_range(0.7, 1.2),
			randf_range(0.8, 1.5)
		)

		await bright.finished

func camera_shake(strength: float, duration: float) -> void:
	if shake_active:
		return

	var camera = get_viewport().get_camera_3d()

	if camera == null:
		return

	shake_active = true

	var elapsed = 0.0

	while elapsed < duration and shake_active:
		var intensity = strength * (1.0 - elapsed / duration)

		camera.h_offset = randf_range(-intensity, intensity)
		camera.v_offset = randf_range(-intensity, intensity)

		await get_tree().create_timer(0.04, false).timeout

		elapsed += 0.04

	camera.h_offset = 0.0
	camera.v_offset = 0.0

	shake_active = false
	
func play_aggressive_knock() -> void:
	var sound = [$KnockingLeft, $KnockingRight].pick_random()

	sound.stop()
	sound.volume_db = randf_range(-5.0, -2.0)
	sound.pitch_scale = randf_range(0.8, 1.0)
	sound.play()

	camera_shake(0.035, 0.4)
	
func breathing_fog() -> void:
	var fog = $VisualEffects/BreathFog

	if fog_tween != null and fog_tween.is_valid():
		fog_tween.kill()

	fog.show()

	var breath_duration = $Breathing.stream.get_length()
	breath_duration /= $Breathing.pitch_scale

	var fade_in = minf(1.2, breath_duration)

	fog_tween = create_tween()

	# Gradually build fog
	fog_tween.tween_property(
		fog, "modulate:a", 0.65, fade_in
	)

	# Keep fog visible while breathing continues
	fog_tween.tween_interval(
		maxf(0.0, breath_duration - fade_in)
	)

	# Gradually clear fog after breathing ends
	fog_tween.tween_property(
		fog, "modulate:a", 0.0, 2.5
	)

	fog_tween.tween_callback(fog.hide)


func clear_breathing_fog() -> void:
	if fog_tween != null and fog_tween.is_valid():
		fog_tween.kill()

	$VisualEffects/BreathFog.modulate.a = 0.0
	$VisualEffects/BreathFog.hide()

func camera_vibration() -> void:
	var camera = get_viewport().get_camera_3d()

	if camera == null:
		return

	vibration_active = true

	while vibration_active and critical_failure_active:
		if not shake_active:
			camera.h_offset = randf_range(-0.003, 0.003)
			camera.v_offset = randf_range(-0.003, 0.003)

		await get_tree().create_timer(0.06, false).timeout

	if not shake_active:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
	
