extends Control

func _process(delta: float) -> void:
	if GlobalVars.notepad_hidden:
		self.hide()
	else:
		self.show()

func _ready() -> void:
	if GlobalVars.tutorial_mode:
		GlobalSignals.emit_signal("level_start")
	else:
		while !GlobalVars.level_created:
			await get_tree().create_timer(0.001).timeout
		GlobalSignals.emit_signal("level_start")
