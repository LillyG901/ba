extends Button

func _pressed() -> void:
	var win_scr = get_node("/root/WinScreen")
	if win_scr:
		win_scr.queue_free()
	
	SaveLoad.save()
	get_tree().change_scene_to_file("res://UI/Homescreen/main_menu.tscn")
