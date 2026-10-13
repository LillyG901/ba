extends Button

@export var loading_display: ProgressBar

func _pressed() -> void:
	loading_display.show()
	start_level(GlobalVars.curLevel)



func start_level(curLevel: int):
	SaveLoad.save()
	GlobalVars.reset_vars()
	
	if get_node("/root/WinScreen"):
		var win_scr = get_node("/root/WinScreen")
		win_scr.queue_free()
	
	# change scene
	get_tree().change_scene_to_file("res://UI/Level/Monsterspawner.tscn")
	
	
	
