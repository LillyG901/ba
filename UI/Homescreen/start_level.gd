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
	
	if curLevel > 50:
		curLevel = 50
	
	#var cur_lvl_seed = GlobalVars.gen_monster_string()
	var cur_lvl_seed = ""
	if !GlobalVars.campaign_mode or len(GlobalVars.campaign_levels) <= 0:
		GlobalVars.campaign_mode = false
		GlobalVars.campaign_levels = GlobalVars.played_levels
		GlobalVars.played_levels = []
		
		var lvl_alph = GlobalVars.full_alphabet.substr(0, (int(curLevel/5) + 1)%12 + 1)
		GlobalVars.alphabet = lvl_alph
		GlobalVars.active_buttons(lvl_alph)
		
		PreloadedLevels.load_pre_level(curLevel)
		
		cur_lvl_seed = GlobalVars.gen_monster_string()
	else:
		var select = randi()%len(GlobalVars.campaign_levels)
		var cur_lvl = GlobalVars.campaign_levels[select]
		var lvl_dif = cur_lvl[0]
		var lvl_specs = cur_lvl[2]
		GlobalVars.campaign_levels.erase(cur_lvl)
		GlobalVars.played_levels.append(cur_lvl)
		
		var lvl_alph = GlobalVars.full_alphabet.substr(0, (int(lvl_dif/5) + 1)%12 + 1)
		GlobalVars.alphabet = lvl_alph
		GlobalVars.active_buttons(lvl_alph)
		cur_lvl_seed = cur_lvl[1]
		
		GlobalVars.monCount = lvl_specs[0]
		GlobalVars.max_spell_length = lvl_specs[1]
		GlobalVars.spell_limit = lvl_specs[2]
		SatSolver.SAT_assignment = lvl_specs[3]
		
		GlobalVars.gen_monsters_randomly = false
		GlobalVars.gen_monster_string()
	
	GlobalVars.level_created = true
	
	GlobalVars.lvl_seed = cur_lvl_seed
	
	# change scene
	get_tree().change_scene_to_file("res://UI/Level/Monsterspawner.tscn")
	


	
