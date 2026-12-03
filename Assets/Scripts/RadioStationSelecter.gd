extends VBoxContainer

signal chng_station(id: String)
@export var buttonprefab : PackedScene

func add_button(buttondata: String) -> void:
	var newbutton: Button = buttonprefab.instantiate()
	newbutton.text = buttondata
	newbutton.pressed.connect(select_station.bind(buttondata))
	
	add_child(newbutton)
	
func select_station(id: String):
	print(id)
	chng_station.emit(id)
