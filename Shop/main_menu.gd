extends Button

func _pressed() -> void:
	var hats = get_tree().get_nodes_in_group("hat_buttons")
	var i = 0
	for hat in hats:
		GlobalVars.hatArray[i] = str(hat.state)
		i += 1
	
	print(GlobalVars.hatArray)
	
	get_tree().change_scene_to_file("res://UI/Homescreen/main_menu.tscn")
