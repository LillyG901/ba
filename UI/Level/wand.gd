extends Button

@export var input: Label
@export var win_scene: PackedScene
@export var lose_scene: PackedScene

func _pressed() -> void:
	# make spell usable for all other classes
	GlobalVars.spell = GlobalVars.translate_glyph_to_alph(input.text)
	GlobalVars.spell_to_map()
	
	# kill monsters
	get_tree().call_group("Mobs", "kill_monster")
	
	# time until win/lose gets displayed
	await get_tree().create_timer(0.5).timeout
	
	if !GlobalVars.tutorial_mode:
		var win_scr = win_scene.instantiate()
		var top_node = get_tree().root
		top_node.add_child(win_scr)
	lvl_end.emit()
	
	
	# evaluate win condition
	if GlobalVars.monCount == GlobalVars.killCount:
		GlobalVars.killCount = 0
		win()
	else:
		GlobalVars.killCount = 0
		lose()
	
	GlobalSignals.emit_signal("level_has_ended")

signal lvl_end

func win():
	GlobalVars.won = true
	#show user result
	if !GlobalVars.tutorial_mode:
		var assignment_display = get_node("/root/WinScreen/Sat_assignment")
		assignment_display.text = ""
		var display = get_node("/root/WinScreen/Label")
		display.text = "You won!"
		#add points/coins/level ups
		if !GlobalVars.campaign_mode:
			if GlobalVars.streak == 0:
				GlobalVars.streak += 1
			else:
				GlobalVars.streak += 0.1
			
			GlobalVars.pointTotal += GlobalVars.star_count*10*GlobalVars.streak + 10
			GlobalVars.curCoins += GlobalVars.star_count 
			if(GlobalVars.pointTotal >= GlobalVars.points_for_lvl_up):
				GlobalVars.level_up()

func lose():
	#show user result
	GlobalVars.won = false
	if !GlobalVars.tutorial_mode:
		if !GlobalVars.campaign_mode:
			GlobalVars.streak = 0
		var display = get_node("/root/WinScreen/Label")
		display.text = "You lost!"
		if !GlobalVars.campaign_mode:
			var assignment_display = get_node("/root/WinScreen/Sat_assignment")
			assignment_display.text = "A successful spell could have looked like this:\n" + SatSolver.SAT_assignment
			#remove points/coins
			GlobalVars.pointTotal -= 10
		
			if(GlobalVars.pointTotal < GlobalVars.last_lvl_points):
				GlobalVars.level_down()
