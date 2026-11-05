extends TextEdit

func _input(event):
	if event.is_action_pressed("cheat_bar_enable_p1"):
		if !self.visible:
			self.show()
		else:
			self.hide()
	if (event.is_action_pressed("send_cheat") and self.visible):
		process_cheat()

func process_cheat():
	var input = self.text
	input = input.split(" ")
	print(input)
	if (input[0] == "set"):
		set_val(input[1], input[2])
		
	elif (input[0] == "enable"):
		if input[1] == "campaign":
			enable_campaign()
		elif input[1] == "reset":
			enable_reset.emit()
			self.placeholder_text = "Done :) Enter another or don't"
		else:
			self.placeholder_text = "I don't know that cheat :(( Try again."
	else:
		self.placeholder_text = "I don't know that cheat :(( Try again."
	self.text = ""
	
func enable_campaign():
	GlobalVars.campaign_mode = !GlobalVars.campaign_mode
	self.placeholder_text = "Done :) Enter another or don't" + " [Campaign? " + str(GlobalVars.campaign_mode) + "]"

signal enable_reset


func set_val(name: String, value: String):
	if(name == "level"):
		GlobalVars.curLevel = int(value)
		self.placeholder_text = "Done :) Enter another or don't"
	elif(name == "coins"):
		GlobalVars.curCoins = int(value)
		self.placeholder_text = "Done :) Enter another or don't"
	elif(name == "points"):
		GlobalVars.pointTotal = int(value)
		self.placeholder_text = "Done :) Enter another or don't"
	else:
		self.placeholder_text = "I don't know that cheat :(( Try again."
	get_tree().call_group("display_data", "update_data")
