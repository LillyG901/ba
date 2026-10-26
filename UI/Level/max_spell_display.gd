extends Label

func _ready() -> void:
	GlobalSignals.connect("level_start", self_update)
	if GlobalVars.tutorial_mode:
		self_update()


func self_update():
	if GlobalVars.spell_limit:
		text = "Maximum spell length: " + str(GlobalVars.max_spell_length)
	else:
		text = ""
