extends TextureButton

func _pressed() -> void:
	lvl_four()
	

func lvl_four():
	GlobalVars.reset_vars()
	GlobalVars.tutorial_mode = true
	
	# Buchstabenknöpfe deaktivieren
	GlobalVars.monCount = 2
	var lvl_alph = 'ᚠᚣᚭ'
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	
	# seed eingeben + seed_level_generator aktivieren
	#
	GlobalVars.lvl_seed = "1|0]1|1].0|2]1|0]."
	GlobalVars.gen_monsters_randomly = false
	
	#spell limit
	GlobalVars.spell_limit = true
	GlobalVars.max_spell_length = 1
	
	get_tree().change_scene_to_file("res://Tutorial/Tutorial 4.tscn")
