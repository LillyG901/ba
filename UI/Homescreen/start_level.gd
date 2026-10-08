extends Button

func _pressed() -> void:
	start_level(GlobalVars.curLevel)



func start_level(curLevel: int):
	SaveLoad.save()
	GlobalVars.reset_vars()

	# set up vars for correct level (think of metric for difficulty)
	GlobalVars.monCount = (GlobalVars.curLevel-1)%10 + 1#0
	
	# potentially disable buttons 'ᚠᚣᚭᚱᚻᛃᛉᛋᛗᛝᛮᛱ'
	var lvl_alph = GlobalVars.full_alphabet.substr(0, (int(curLevel/5) + 2)%12)
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	
	
	if get_node("/root/WinScreen"):
		var win_scr = get_node("/root/WinScreen")
		win_scr.queue_free()
	
	# change scene
	get_tree().change_scene_to_file("res://UI/Level/Monsterspawner.tscn")
	
	
	
