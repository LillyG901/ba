extends Node2D

func _ready() -> void:
	lvl_one()

func lvl_one():
	# notepad deaktivieren
	GlobalVars.notepad_hidden = true
	
