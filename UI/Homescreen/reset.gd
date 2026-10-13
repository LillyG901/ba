extends Button

func _pressed() -> void:
	GlobalVars.curCoins = 0
	GlobalVars.curLevel = 1
	GlobalVars.pointTotal = 0
	GlobalVars.points_for_lvl_up = 100
	GlobalVars.points_for_lvl_down = 0
	GlobalVars.last_lvl_points = 0
	GlobalVars.curHat = [null]
	GlobalVars.hatArray = '0000'
	
	get_tree().call_group("display_data", "update_data")


func _on_text_edit_enable_reset() -> void:
	self.show()
