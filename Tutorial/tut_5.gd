extends TextureButton

func _pressed() -> void:
	lvl_five()
	

func lvl_five():
	GlobalVars.reset_vars()
	GlobalVars.tutorial_mode = true
	
	# Buchstabenknöpfe deaktivieren
	GlobalVars.monCount = 1
	var lvl_alph = 'ᚠᚣᚭ'
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	
	# seed eingeben + seed_level_generator aktivieren
	GlobalVars.lvl_seed = "1|0]0|0]."
	GlobalVars.gen_monsters_randomly = false
	
	#spell limit
	
	get_tree().change_scene_to_file("res://Tutorial/Tutorial 5.tscn")
