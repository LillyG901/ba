extends Node2D

#0|5]0|11]1|11].1|5].0|3]1|6]0|7].1|11]1|0]0|6].1|2]0|2].
var test_seed = "1|5]0|11]1|11].1|3].0|10]1|1].0|2].1|6]0|6]1|1].0|9]1|5].1|9].1|8]0|8]."


func _ready() -> void:
	
	#var levelS = PreloadedLevels.fill_level_bank()
	#for i in range(5):
		#var mons = 0
		#var lvl = ""
		#var j = 0
		#while mons > 6 or mons < 4:
			#j = randi_range(10, 28)
			#var lvl_list = PreloadedLevels.preloaded_level_bank[str(j)]
			#var k = randi()%len(lvl_list)
			#lvl = lvl_list[k]
			#mons = lvl[1][0]
		#print(str(lvl) + " level " + str(j))
	#for level in levelS:
		#print("this is level " + str(level))
		#print(levelS[level])
		#print("-----------------------------------------")
	
	var levelS = PreloadedLevels.fill_level_bank()
	
	PreloadedLevels.load_preload_level_bank()
	
	print(PreloadedLevels.preloaded_level_bank)
	
	return

func remix_glyphs(lvl: String, solution: String):
	var nums = []
	var remix_map = {}
	for i in range(len(GlobalVars.alphabet)):
		nums.append(i)
		remix_map.get_or_add(i, null)
	
	while len(nums) != 0:
		var rand = randi()%len(GlobalVars.alphabet)
		if remix_map[rand] == null:
			remix_map[rand] = nums[0]
			nums.erase(nums[0])
	
	#print(remix_map)
	
	var mons = lvl.split(".")
	mons.erase("")
	
	var new_lvl_string = ""
	for mon in mons:
		var glyphs = mon.split("]")
		glyphs.erase("")
		for glyph in glyphs:
			var glyph_split = glyph.split("|")
			glyph_split.erase("")
			var remixed_glyph = int(glyph_split[1])
			new_lvl_string += glyph_split[0] + "|" + str(remix_map[remixed_glyph]) + "]"
		new_lvl_string += "."
	
	var new_solution = ""
	
	for glyph in solution:
		if glyph == "" or glyph == " " or glyph == "ᛵ":
			new_solution += glyph
		else:
			var num = GlobalVars.alphabet.find(glyph)
			var remix_glyph = remix_map[num]
			new_solution += GlobalVars.alphabet[remix_glyph]
	
	return [SatSolver.convert_seed_to_formula(new_lvl_string, SatSolver.form_display), new_solution]
