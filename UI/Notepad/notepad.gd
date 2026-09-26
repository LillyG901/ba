extends Control

func _process(delta: float) -> void:
	if GlobalVars.notepad_hidden:
		self.hide()
	else:
		self.show()
