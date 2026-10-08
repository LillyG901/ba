extends TextureButton

func _pressed() -> void:
	lvl_two()
	

func lvl_two():
	GlobalVars.reset_vars()
	GlobalVars.tutorial_mode = true
	
	# Buchstabenknöpfe deaktivieren
	GlobalVars.monCount = 3
	var lvl_alph = 'ᚠᚣᚭ'
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	
	# seed eingeben + seed_level_generator aktivieren
	GlobalVars.lvl_seed = "1|0].0|1].0|2]."
	GlobalVars.gen_monsters_randomly = false
	
	get_tree().change_scene_to_file("res://Tutorial/Tutorial 2.tscn")
