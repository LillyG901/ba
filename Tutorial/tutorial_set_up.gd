extends Node2D

func _ready() -> void:
	lvl_one()

func lvl_one():
	# notepad deaktivieren
	GlobalVars.notepad_hidden = true
	
	# tooltips aktivieren
	var nxt_button = get_node("/root/Tutorial1/Control/PopupPanel/MarginContainer/VBoxContainer/MarginContainer2/Button")
	nxt_button.i = 2
	
	# buttons highlighten
	
	
	# next level aktivieren
