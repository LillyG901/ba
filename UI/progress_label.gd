extends Label

func _process(_delta: float) -> void:
	self.text = str(GlobalVars.pointTotal) + "/" + str(GlobalVars.points_for_lvl_up)
