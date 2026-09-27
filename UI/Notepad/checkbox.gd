extends Button

func _pressed() -> void:
	if(self.text == "        "):
		text = "   🗸   "
	elif (text == "   🗸   "):
		text = "  ⨉  "
	else:
		text = "        "
