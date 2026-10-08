extends TextureButton

func _pressed() -> void:
	lvl_two()
	

func lvl_two():
	GlobalVars.reset_vars()
	GlobalVars.tutorial_mode = true
	
	# Buchstabenknöpfe deaktivieren
	GlobalVars.monCount = 1
	var lvl_alph = 'ᚠᚣ'
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	
	# seed eingeben + seed_level_generator aktivieren
	GlobalVars.lvl_seed = "1|0]."
	GlobalVars.gen_monsters_randomly = false
	
	get_tree().change_scene_to_file("res://Tutorial/Tutorial 1.tscn")
