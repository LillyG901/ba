extends Button

@export var opposite: Button
@export var input: Label
var curPressed = false

func _pressed() -> void:
	if curPressed:
		opposite.disabled = false
		input.text = input.text.replace(self.text+" ", "")
	else:
		opposite.disabled = true
		input.text += self.text + " "
	curPressed = !curPressed
