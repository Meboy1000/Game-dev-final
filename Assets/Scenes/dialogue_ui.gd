extends Control

@onready var speaker_label = $VBoxContainer/SpeakerLabel
@onready var dialogue_label = $VBoxContainer/DialogueLabel
@onready var choices = $VBoxContainer/Choices


func _ready():
	show_intro()


func show_intro():
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = (
		"Hello? Is anyone receiving this transmission?\n\n"
		+ "Can anyone hear me? I've been trying to reach someone for hours.\n\n"
		+ "I thought I was the only one left out here."
	)

	clear_choices()

	add_choice("Who is this?", show_who)
	add_choice("Where are you located?", show_location)
	add_choice("What happened?", show_what_happened)


func show_who():
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = (
		"My name is Elias. I'm part of a research crew.\n\n"
		+ "Well... I was."
	)

	clear_choices()

	add_choice("What happened to your crew?", show_crew)
	add_choice("Are you still at the research station?", show_station)


func show_location():
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = (
		"I'm not entirely sure. My navigation system stopped working a while ago.\n\n"
		+ "I've been drifting for what feels like days."
	)

	clear_choices()

	add_choice("Can you send your coordinates?", show_coordinates)
	add_choice("Have you tried contacting anyone else?", show_contact)


func show_what_happened():
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = (
		"There was an accident. At least, that's what I thought initially.\n\n"
		+ "Something doesn't feel right anymore."
	)

	clear_choices()

	add_choice("What do you mean?", show_meaning)
	add_choice("You should try to get some rest.", show_rest)



func show_crew():
	show_response("I don't know what happened to them. One by one, they stopped answering.")


func show_station():
	show_response("I left the station, but I don't remember how far I've traveled.")


func show_coordinates():
	show_response("I've tried, but the numbers keep changing. None of them make sense.")


func show_contact():
	show_response("I have. You're the first person who's answered.")


func show_meaning():
	show_response("I keep hearing voices over the radio. But there shouldn't be anyone else out here.")


func show_rest():
	show_response("Maybe you're right. It's just... every time I close my eyes, I hear it again.")


func show_response(response_text):
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = response_text

	clear_choices()
	add_choice("Continue", show_ending)


func show_ending():
	speaker_label.text = "UNKNOWN ASTRONAUT:"
	dialogue_label.text = (
		"Listen, I don't know how long this signal will last.\n\n"
		+ "If you come across anything unusual out there... just be careful.\n\n"
		+ "*Radio static*"
	)

	clear_choices()
	add_choice("Continue", show_terminated)


func show_terminated():
	speaker_label.text = "SYSTEM"
	dialogue_label.text = "TRANSMISSION TERMINATED."

	clear_choices()


func add_choice(button_text, action):
	var button = Button.new()
	button.text = button_text
	button.add_theme_font_size_override("font_size", 32)
	button.pressed.connect(action)
	choices.add_child(button)


func clear_choices():
	for child in choices.get_children():
		child.queue_free()
