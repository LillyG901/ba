extends Node2D

#0|5]0|11]1|11].1|5].0|3]1|6]0|7].1|11]1|0]0|6].1|2]0|2].
var test_seed = "1|5]0|11]1|11].1|3].0|10]1|1].0|2].1|6]0|6]1|1].0|9]1|5].1|9].1|8]0|8]."
var cur_overlap_dictonary = {}

func _ready() -> void:
	'var new_lvl = test_seed
	for i in range(10):
		var mons = new_lvl.split(".")
		mons.erase("")
		new_lvl = _rem_one_glyph_mon(mons, new_lvl)
		print(new_lvl)
		'
	var levels = PreloadedLevels.fill_level_bank()
	for key in levels.keys():
		print("")
		print("level with difficulty " + str(key))
		print("")
		print(levels[key])
		print("___________________________________________________")


func _rem_one_glyph_mon(monsters: Array, lvl: String) -> String:
	if cur_mon_count > 1:
		var new_lvl_string = ""
		var one_glyph_mon_found = false
		for mon in monsters:
			var mon_str = str(mon) + "."
			if !one_glyph_mon_found:
				var mon_parts = mon.split("]")
				if len(mon_parts) == 2:
					one_glyph_mon_found = true
					mon_str = ""
			new_lvl_string += mon_str
		return new_lvl_string
	else:
		return lvl


var cur_mon_count = 8
var cur_max_spell_len = 6
var cur_max_spell_len_active = true
var cur_shortest_possible_spell = 6
var cur_tautology_count = 0
var cur_max_glyphs_per_mon = 0
var cur_single_glyph_mon_count = 0
var cur_overlap_count = 0
var cur_solution_count = 0
var cur_total_glyphs = 0


func get_score(lvl:String) -> int:
	var score = 0
	var alphabet_length = len(GlobalVars.alphabet)
	
	# range 1-20, all monster related attributes
	score += (cur_mon_count - (cur_tautology_count + cur_single_glyph_mon_count)*10)*3 
	
	# range 0-10, alphabet 
	var pl_count = eval_pure_literals(lvl)
	score += (alphabet_length - 2 - pl_count)
	

	# range 0-11, spell-length related attributes
	score += ((alphabet_length-1) - (cur_max_spell_len - cur_shortest_possible_spell))*int(cur_max_spell_len_active)
	
	
	# range 0-16, overlaps 
	if cur_total_glyphs != 0:
		var overlap_percent = cur_overlap_count/cur_total_glyphs
		score += 20*overlap_percent
	#print("+overlap_score" + str(score))
	
	# range 0-20, solutions
	'var solution_percent = cur_solution_count/(pow(3, alphabet_length))
	if solution_percent >= 0.8:
		solution_percent = 1
	if solution_percent <= 0.2:
		solution_percent = 1-solution_percent
	elif cur_solution_count == 1:
		solution_percent = 0
	score += (10%GlobalVars.curLevel)*(1-solution_percent)'
	#print("+solutions_score" + str(score))
	
	
	return score

func eval_pure_literals(lvl: String):
	var pure_lit_count = 0
	create_overlap_dict(lvl)
	for rune in cur_overlap_dictonary:
		var r_array = rune.split("")
		var opp_rune = "" + str(1-int(r_array[0])) + "|" + str(r_array[2])
		if !cur_overlap_dictonary.has(opp_rune):
			pure_lit_count += 1
	return pure_lit_count



func eval_lvl(lvl: String) -> int:
	
	var monsters = lvl.split(".")
	monsters.erase("")
	
	var single_glyph_mons = 0
	var tautologies = 0
	var total_glyphs = 0
	var mon_count = 0 
	
	for mon in monsters:
		mon_count += 1
		var glyphs = mon.split("]")
		var glyph_dict = {}
		var cur_glyph_count = len(glyphs)
		
		# total glyphs
		total_glyphs += cur_glyph_count
		# max glyphs
		if  cur_glyph_count > cur_max_glyphs_per_mon:
			cur_max_glyphs_per_mon = len(glyphs)
		# single glyph mons
		if cur_glyph_count == 1:
			single_glyph_mons += 1
		# tautologies
		for glyph in glyphs:
			var opp_glyph = glyph.split("")
			opp_glyph[0] = str(1 - int(opp_glyph[0]))
			if !glyph_dict.has(opp_glyph):
				glyph_dict.get_or_add(opp_glyph)
			else:
				tautologies += 1
	
	# overlaps
	var overlap_count = 0
	for key in cur_overlap_dictonary.keys():
		overlap_count += cur_overlap_dictonary[key]
	
	#solutions
	#cur_solution_count = eval_solution_count(lvl)
	cur_overlap_count = overlap_count
	cur_tautology_count = tautologies
	cur_total_glyphs = total_glyphs
	cur_mon_count = mon_count
	cur_single_glyph_mon_count = single_glyph_mons
	
	return get_score(lvl)

func _add_overlap(monsters: Array) -> String:
	var new_lvl_string = ""
	var i = randi()%len(monsters)
	var j = 0
	for mon in monsters:
		if i == j:
			var mon_glyphs = mon.split("]")
			mon_glyphs.erase("")
			var glyph_str = ""
			var override_pos = randi()%3
			var l = 0
			# add overlapping glyph: either replace glyph in monster or add new glyph
			if (len(cur_overlap_dictonary.keys()) == 0):
				create_overlap_dict(test_seed)
			var k = randi()%len(cur_overlap_dictonary.keys())
			if !mon_glyphs.has(cur_overlap_dictonary.keys()[k]):
				if len(mon_glyphs) < 3:
					for glyph in mon_glyphs:
						glyph_str += glyph + "]"
					glyph_str += cur_overlap_dictonary.keys()[k] + "]"
				else:
					for glyph in mon_glyphs:
						if l == override_pos:
							glyph_str += cur_overlap_dictonary.keys()[k] + "]"
						else:
							glyph_str += glyph + "]"
						l += 1
			else:
				for glyph in mon_glyphs:
						glyph_str += glyph + "]"
			new_lvl_string += glyph_str + "."
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string

func create_overlap_dict(lvl: String):
	cur_overlap_dictonary = {}
	var overlap_str = lvl.remove_chars(".")
	overlap_str = overlap_str.split("]")
	overlap_str.erase("")
	overlap_str.erase(" ")
	for glyph in overlap_str:
		if cur_overlap_dictonary.has(glyph):
			cur_overlap_dictonary[glyph] += 1
		else:
			cur_overlap_dictonary.get_or_add(glyph, 0)
