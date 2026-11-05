extends Label

func _ready() -> void:
	await get_tree().create_timer(0.1).timeout
	if !GlobalVars.campaign_mode:
		self.text += str(GlobalVars.streak)
	else:
		self.text = ""
