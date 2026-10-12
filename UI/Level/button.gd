extends Button

@export var opposite: Button
@export var input: Label
var curPressed = false

func _pressed() -> void:
	if curPressed:
		opposite.disabled = false
		input.text = input.text.replace(self.text+" ", "")
		GlobalVars.cur_spell_length -= 1
		if GlobalVars.spell_limit:
			if GlobalVars.cur_spell_length < GlobalVars.max_spell_length:
				var buttons = get_tree().get_nodes_in_group("Buttons")
				for button in buttons:
					var b1 = button.get_child(0)
					b1.spell_length_enable()
	else:
		opposite.disabled = true
		input.text += self.text + " "
		GlobalVars.cur_spell_length += 1
		if GlobalVars.spell_limit:
			if GlobalVars.cur_spell_length == GlobalVars.max_spell_length:
				var buttons = get_tree().get_nodes_in_group("Buttons")
				for button in buttons:
					var b1 = button.get_child(0)
					b1.spell_length_disable()
	curPressed = !curPressed

func spell_length_disable():
	#this should only disable buttons that are not a part of the spell yet
	if !self.disabled and !opposite.disabled:
		self.disabled = true
		opposite.disabled = true

func spell_length_enable():
	#this should only enable buttons that are not a part of the spell yet
	if self.disabled and opposite.disabled:
		self.disabled = false
		opposite.disabled = false
