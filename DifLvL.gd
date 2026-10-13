extends Node

# vars
var lvl_str = ""

var best_mon_count = 0
var best_max_spell_len = 0
var best_max_spell_len_active = false
var best_tautology_count = 0
var best_max_glyphs_per_mon = 0
var best_single_glyph_mon_count = 0
var best_overlap_dictonary = {}
var best_overlap_count = 0
var best_solution_count = 0
var best_total_glyphs = 0

var cur_mon_count = 0
var cur_max_spell_len = 0
var cur_max_spell_len_active = false
var cur_tautology_count = 0
var cur_max_glyphs_per_mon = 0
var cur_single_glyph_mon_count = 0
var cur_overlap_dictonary = {}
var cur_overlap_count = 0
var cur_solution_count = 0
var cur_total_glyphs = 0

# variables for loading screen
var it = 0
var reps = 100

# level creator
## create Level -> setup  monCount,maxSpellLength, maxspellLengthactive; call gen_rnd_m_string (move here)
## evaluate Level
## while difficulty incorrect
### mutate 
### evaluate level
## set GlobalVars. [monCount, maxSpellLength, maxspellLengthactive] = [monCount, maxSpellLength, maxspellLengthactive]
## reset Vars in here
## return level -> called in GlobalVars insteadof gen_rnd_m_string
func create_dif_lvl(difficulty: int) -> String:
	var lvl_alph = GlobalVars.full_alphabet.substr(0, (int(difficulty/5) + 1)%12 + 1)
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	var min_mons = 1
	var max_mons = 10
	reps = 100
	if (len(GlobalVars.alphabet) > 10):
		min_mons = 8
		reps = 15
		
	if (len(GlobalVars.alphabet) < 4):
		max_mons = 5
	
	var cur_dif = 0
	while(true):
		
		cur_mon_count = randi_range(min_mons,max_mons)
		var spell_modif = randi()%2
		if spell_modif == 1:
			cur_max_spell_len_active = true
		
		lvl_str = gen_rnd_m_seed(cur_mon_count)
		cur_dif = eval_lvl(lvl_str)
		print("this lvl is scored:" + str(cur_dif))
		update_best_vals()
		reset_cur_vars()
		
		if (abs(difficulty-cur_dif) < 5):
			break
	
	cur_max_spell_len = cur_shortest_possible_spell + 2
	it = 0 
	while it < reps:
		it += 1
		print(it)
		#reset_cur_vars()
		var mutated_lvl = mutate(difficulty - cur_dif, lvl_str)
		var mutated_dif = eval_lvl(mutated_lvl)
		if abs(mutated_dif-difficulty) < abs(cur_dif-difficulty):
			lvl_str = mutated_lvl
			cur_dif = mutated_dif
			update_best_vals()
			reset_cur_vars()
		#print("difficulty" + str(cur_dif))
		if cur_dif <= difficulty + 1 and cur_dif >= difficulty - 1:
			break
	
	
	print("It took "+ str(it) + " mutations to generate this nice level :D: " + lvl_str)
	
	print("It has difficulty: "+ str(cur_dif) + ". It should have had: " + str(difficulty))
	
	GlobalVars.monCount = best_mon_count
	
	GlobalVars.max_spell_length = best_max_spell_len
	GlobalVars.spell_limit = best_max_spell_len_active
	
	SatSolver.SAT_assignment = best_shortest_solution
	reset_vars()
	GlobalSignals.emit_signal("finished_lvl_generation")
	GlobalVars.level_created = true
	
	return lvl_str

func update_best_vals() -> void:
	best_mon_count = cur_mon_count
	best_max_spell_len = cur_max_spell_len
	best_max_spell_len_active = cur_max_spell_len_active
	best_tautology_count = cur_tautology_count
	best_max_glyphs_per_mon = cur_max_glyphs_per_mon
	best_single_glyph_mon_count = cur_single_glyph_mon_count
	best_overlap_dictonary = cur_overlap_dictonary
	best_overlap_count = cur_overlap_count
	best_solution_count =  cur_solution_count
	best_shortest_possible_spell = cur_shortest_possible_spell
	best_shortest_solution = cur_shortest_solution

func gen_rnd_m_seed(mon_count: int):
	var gen_seed = ""
	#var monsters = get_tree().get_nodes_in_group("Mobs")
	for mon in range(mon_count):
		var length = randi_range(1,3)
		for i in range(length):
			var neg = randi()%GlobalVars.negation.length()
			var alph = randi()%GlobalVars.alphabet.length()
			gen_seed += str(neg) + '|' + str(alph) + "]"
		gen_seed += "."
	
	if(SatSolver._solvable(SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))):
		print(gen_seed)
		GlobalVars.lvl_seed = gen_seed
		return gen_seed
	else:
		print("unsolvable: " + SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))
		return gen_rnd_m_seed(mon_count)

func get_score() -> int:
	var score = 0
	var alphabet_length = len(GlobalVars.alphabet)
	
	# range 1-23, all monster related attributes
	score += (cur_mon_count - (cur_tautology_count + cur_single_glyph_mon_count))*2 + cur_max_glyphs_per_mon
	
	# range 0-10, alphabet 
	score += alphabet_length - 2
	
	
	#print("monscore" + str(score))
	# range 0-11, spell-length related attributes
	score += ((alphabet_length-1) - (cur_max_spell_len - cur_shortest_possible_spell))*int(cur_max_spell_len_active)
	#score += *(1-int(cur_max_spell_len_active))
	#print("+spell_score" + str(score))
	
	# range 0-16, overlaps 
	if cur_total_glyphs != 0:
		var overlap_percent = cur_overlap_count/cur_total_glyphs
		if overlap_percent > 0.8:
			overlap_percent = 1 - overlap_percent
		score += 20*overlap_percent
	#print("+overlap_score" + str(score))
	
	# range 0-20, solutions
	var solution_percent = cur_solution_count/(pow(3, alphabet_length))
	if solution_percent >= 0.8:
		solution_percent = 1
	if solution_percent <= 0.2:
		solution_percent = 1-solution_percent
	elif cur_solution_count == 1:
		solution_percent = 0
	score += (20%GlobalVars.curLevel)*(1-solution_percent)
	#print("+solutions_score" + str(score))
	
	return score


# evaluate level
## known: monCount, maxSpellLength, maxspellLengthactive
## split up string into parts to evaluate tautologies, maxGlyphCount, singleGlyphMons, totalglyphs
## create dictonary of Glyphs used in the Level: glyph: count
## save overlap in a dictonary: add up nrs saved there
## eval solCount in own method
## 
## return getScore 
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
	cur_solution_count = eval_solution_count(lvl)
	cur_overlap_count = overlap_count
	cur_tautology_count = tautologies
	cur_total_glyphs = total_glyphs
	cur_mon_count = mon_count
	cur_single_glyph_mon_count = single_glyph_mons
	
	return get_score()

func create_overlap_dict(lvl: String):
	cur_overlap_dictonary = {}
	var overlap_str = lvl.remove_chars(".")
	overlap_str = overlap_str.split("]")
	overlap_str.erase("")
	for glyph in overlap_str:
		if cur_overlap_dictonary.has(glyph):
			cur_overlap_dictonary[glyph] += 1
		else:
			cur_overlap_dictonary.get_or_add(glyph, 0)



var best_shortest_possible_spell = 12
var cur_shortest_possible_spell = 12
var best_shortest_solution = "ABCDEFGHIJKL"
var cur_shortest_solution = "ABCDEFGHIJKL"

# eval solCount
## if max_spell length: set minimum
func eval_solution_count(lvl: String):
	var substrings = create_all_substrings(GlobalVars.translate_glyph_to_alph(GlobalVars.alphabet))
	var total_solutions = 0
	for element in substrings:
		var formula = GlobalVars.translate_glyph_to_alph(SatSolver.convert_seed_to_formula(lvl, SatSolver.form_intern))
		var sol_c =  SatSolver._solution_count(formula, element, "")
		total_solutions += sol_c[0]
		var glyph_count_sol = sol_c[1].replace(" ", "")
		glyph_count_sol = sol_c[1].replace("ᛵ", "")
		var glyph_count_cur = cur_shortest_solution.replace("ᛵ", "")
		if sol_c[0] != 0 and len(glyph_count_sol) < len(glyph_count_cur):
			cur_shortest_solution = GlobalVars.translate_alph_to_glyph(sol_c[1])
			#print("shortest sol: " + cur_shortest_solution)
			cur_shortest_possible_spell = len(sol_c[1]) - 1
	return total_solutions

func create_all_substrings(input_string: String) -> Array:
	var result = []
	for letter in input_string:
		var new_strings = []
		for i in range(len(result)):
			var new_substring = result[i] + letter
			new_strings.append(new_substring)
		result.append_array(new_strings)
		result.append(letter)
	result.append("")
	return result

# X mutate
## potentially mutate spell_len active/spell len
## go through mons
### mutation prob
#### if mutated:
##### mutate monster prob
##### if mutate monster:
###### change one glyph at random
##### else add/remove monster
# difficulty modifier influences in which direction values are skewed - -> easier, + -> more difficult
## possible mutations:
### add/remove tautology 				-/+
### add/remove random monster			++/-- 				(this could change solvability)
### add/remove monster w 1 glyph		---/++				(this could change solvability)
### add/remove glyphs from monsters		++/--				(this could change solvability)
### add/remove overlaps					-/+					(this could change solvability)
### add/remove spell_length				--/++				(ensure length >= min_length)
### turn spell_limit on/off				+++/---				(set spell limit to min +2)
func mutate(difficulty_modifier: int, lvl: String) -> String:
	var mons = lvl.split(".")
	mons.erase("")
	var new_lvl_seed = ""
	if len(mons) == 0:
		return lvl
	# check addablity/removability
	
	var probability = randi()%100 + 1
	var mut_probability = randi()%100 + 1
	
	if difficulty_modifier > 3:
		probability -= difficulty_modifier
		if (mut_probability > 75):
			new_lvl_seed = significantly_harder(mons, probability)
			new_lvl_seed = mutate(difficulty_modifier, lvl)
		elif (mut_probability > 90):
			new_lvl_seed = significantly_harder(mons, probability)
		else:
			new_lvl_seed = slightly_harder(mons, probability)
	elif difficulty_modifier > 0:
		probability -= difficulty_modifier
		if (mut_probability > 50):
			new_lvl_seed = slightly_harder(mons, probability)
		else:
			new_lvl_seed = significantly_harder(mons, probability)
	elif difficulty_modifier > -3:
		probability += difficulty_modifier
		if (mut_probability > 75):
			new_lvl_seed = slightly_easier(mons, probability)
		else:
			new_lvl_seed = significantly_easier(mons, probability)
	else:
		probability += difficulty_modifier
		if (mut_probability > 75):
			new_lvl_seed = significantly_easier(mons, probability)
			new_lvl_seed = mutate(difficulty_modifier, lvl)
		elif (mut_probability > 90):
			new_lvl_seed = significantly_easier(mons, probability)
		else:
			new_lvl_seed = slightly_easier(mons, probability)
	
	var solvable = SatSolver._solvable(SatSolver.convert_seed_to_formula(new_lvl_seed, SatSolver.form_intern))
	if !solvable:
		return lvl
	else:
		# check nr of solutions 
		# potentially mess with spell length
		
		return new_lvl_seed

func slightly_easier(mons: Array, prob: int) -> String:
	var new_lvl_str = lvl_str 
	if prob < 25:
		new_lvl_str = _add_overlap(mons)
	elif prob < 50:
		new_lvl_str = _add_rnd_glyph(mons)
	elif prob < 75:
		new_lvl_str = _rem_rnd_glyph(mons)
	else:
		if best_mon_count > 1:
			new_lvl_str = _rem_tautology(mons)
	return new_lvl_str

func significantly_easier(mons: Array, prob: int)-> String:
	var new_lvl_str = lvl_str
	if prob < 50:
		if best_mon_count > 1:
			new_lvl_str = _rem_rnd_mon(mons)
	elif prob < 75:
		cur_max_spell_len_active = false
	else:
		if best_mon_count > 1:
			new_lvl_str = _add_one_glyph_mon(lvl_str)
	return new_lvl_str

func slightly_harder(mons: Array, prob: int)-> String:
	var new_lvl_str = lvl_str
	if prob < 25:
		new_lvl_str = _rem_overlap(mons)
	elif prob < 50:
		new_lvl_str = _rem_rnd_glyph(mons)
	elif prob < 75:
		new_lvl_str = _add_rnd_glyph(mons)
	else:
		if best_mon_count < 10:
			new_lvl_str = _add_tautology(lvl_str)
	return new_lvl_str

func significantly_harder(mons: Array, prob: int)-> String:
	
	var new_lvl_str = lvl_str
	if prob < 25:
		if best_mon_count < 10:
			new_lvl_str = _add_rnd_mon(lvl_str)
	elif prob < 50:
		if !cur_max_spell_len_active:
			cur_max_spell_len_active = true
			cur_max_glyphs_per_mon = best_shortest_possible_spell + 2
	elif prob < 75:
		new_lvl_str = _rem_one_glyph_mon(mons)
	else:
		if(best_shortest_possible_spell > best_max_glyphs_per_mon):
			cur_max_glyphs_per_mon = best_max_glyphs_per_mon - 1
	return new_lvl_str


func _rem_tautology(monsters: Array) -> String:
	if cur_mon_count > 1:
		var tautology_found = false
		var new_lvl_string = ""
		for mon in monsters:
			var glyphs = mon.split("]")
			glyphs.erase("")
			var mon_string = str(mon) + "."
			if !tautology_found:
				while len(glyphs) > 0:
					var cur_glyph = glyphs[0]
					var cur_sign = cur_glyph[0]
					glyphs.erase(cur_glyph)
					cur_glyph = cur_glyph.split("|")
					for glyph in glyphs:
						glyph = glyph.split("|")
						if glyph[0]!= cur_sign:
							if glyph[1] == cur_glyph[1]:
								tautology_found = true
								mon_string = ""
			new_lvl_string += mon_string
		cur_mon_count -= 1
		return new_lvl_string
	else:
		return lvl_str
func _add_tautology(lvl: String) -> String:
	if cur_mon_count < 10:
		var length = randi()%2 + 2
		var new_lvl_string = lvl
		var neg = randi()%GlobalVars.negation.length()
		var alph = randi()%GlobalVars.alphabet.length()
		new_lvl_string += str(neg) + '|' + str(alph) + "]"
		neg = 1 - neg
		new_lvl_string += str(neg) + '|' + str(alph) + "]"
		if length == 3:
			neg = randi()%GlobalVars.negation.length()
			alph = randi()%GlobalVars.alphabet.length()
			new_lvl_string += str(neg) + '|' + str(alph) + "]"
		new_lvl_string += "."
		return new_lvl_string
	else:
		return lvl_str
func _rem_rnd_mon(monsters: Array) -> String:
	if cur_mon_count > 1:
		var new_lvl_string = ""
		var i = randi()%len(monsters)
		var j = 0
		for mon in monsters:
			if i == j:
				new_lvl_string += ""
			else:
				new_lvl_string += str(mon) + "."
			j += 1
		return new_lvl_string
	else:
		return lvl_str
func _add_rnd_mon(lvl: String) -> String:
	if cur_mon_count < 10:
		var length = randi()%3 + 1
		var new_lvl_string = lvl
		for i in range(length):
			var neg = randi()%GlobalVars.negation.length()
			var alph = randi()%GlobalVars.alphabet.length()
			new_lvl_string += str(neg) + '|' + str(alph) + "]"
		new_lvl_string += "."
		return new_lvl_string
	else:
		return lvl_str
func _rem_one_glyph_mon(monsters: Array) -> String:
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
		return lvl_str
func _add_one_glyph_mon(lvl: String) -> String:
	if cur_mon_count < 10:
		var new_lvl_string = lvl
		var neg = randi()%GlobalVars.negation.length()
		var alph = randi()%GlobalVars.alphabet.length()
		new_lvl_string += str(neg) + '|' + str(alph) + "]"
		new_lvl_string += "."
		return new_lvl_string
	else:
		return lvl_str
func _rem_rnd_glyph(monsters: Array) -> String:
	var new_lvl_string = ""
	var i = randi()%len(monsters)
	var j = 0
	for mon in monsters:
		if i == j:
			var mon_glyphs = mon.split("]")
			mon_glyphs.erase("")
			var glyph_str = ""
			# glyph can only be deleted if more than one glyph is there
			var k = len(mon_glyphs) + 1
			if len(mon_glyphs) > 1:
				k = randi()%len(mon_glyphs)
			var l = 0
			for glyph in mon_glyphs:
				if l == k:
					glyph_str += ""
				else:
					glyph_str += glyph + "]"
				l += 1
			
			new_lvl_string += glyph_str + "."
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string
func _add_rnd_glyph(monsters: Array) -> String:
	var new_lvl_string = ""
	var i = randi()%len(monsters)
	var j = 0
	for mon in monsters:
		if i == j:
			var mon_glyphs = mon.split("]")
			mon_glyphs.erase("")
			var glyph_str = ""
			for glyph in mon_glyphs:
				glyph_str += glyph + "]"
			# glyph can only be added if less than three glyphs are there
			if len(mon_glyphs) < 3:
				var neg = randi()%GlobalVars.negation.length()
				var alph = randi()%GlobalVars.alphabet.length()
				glyph_str += str(neg) + '|' + str(alph) + "]"
			new_lvl_string += glyph_str + "."
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string
func _rem_overlap(monsters: Array) -> String:
	var new_lvl_string = ""
	var i = cur_overlap_dictonary.find_key(true)
	var overlap_found = false
	
	for mon in monsters:
		var mon_glyphs = mon.split("]")
		mon_glyphs.erase("")
		var glyph_str = ""
		for glyph in mon_glyphs:
			if !overlap_found:
				if glyph == i:
					var neg = randi()%GlobalVars.negation.length()
					var alph = randi()%GlobalVars.alphabet.length()
					glyph_str += str(neg) + '|' + str(alph) + "]"
				else:
					glyph_str += str(glyph) + "]"
			else:
				glyph_str += str(glyph) + "]"
		new_lvl_string += glyph_str + "."
	return new_lvl_string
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
				create_overlap_dict(lvl_str)
			var k = randi()%len(cur_overlap_dictonary.keys())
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
			new_lvl_string += glyph_str + "."
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string


# resetVars
func reset_vars() -> void:
	best_mon_count = 0
	best_max_spell_len = 0
	best_max_spell_len_active = false
	best_tautology_count = 0
	best_max_glyphs_per_mon = 0
	best_single_glyph_mon_count = 0
	best_overlap_dictonary = {}
	best_overlap_count = 0
	best_solution_count =  0
	best_shortest_possible_spell = 12
	best_shortest_solution = "ABCDEFGHIJKL"
	reset_cur_vars()

func reset_cur_vars() -> void:
	cur_mon_count = 0
	cur_max_spell_len = 0
	cur_max_spell_len_active = false
	cur_tautology_count = 0
	cur_max_glyphs_per_mon = 0
	cur_single_glyph_mon_count = 0
	cur_overlap_dictonary = {}
	cur_overlap_count = 0
	cur_solution_count = 0
	cur_shortest_possible_spell = 12
	cur_shortest_solution = "ABCDEFGHIJKL"
	cur_total_glyphs = 0
