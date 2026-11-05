extends Node

# vars
var lvl_str = ""

var best_mon_count = 0
var best_max_spell_len = 12
var best_max_spell_len_active = false
var best_tautology_count = 0
var best_max_glyphs_per_mon = 0
var best_single_glyph_mon_count = 0
var best_overlap_dictonary = {}
var best_overlap_count = 0
var best_solution_count = 0
var best_total_glyphs = 0
var best_pure_literals = 0
var best_alph_len = 0

var cur_mon_count = 0
var cur_max_spell_len = 12
var cur_max_spell_len_active = false
var cur_tautology_count = 0
var cur_max_glyphs_per_mon = 0
var cur_single_glyph_mon_count = 0
var cur_overlap_dictonary = {}
var cur_overlap_count = 0
var cur_solution_count = 0
var cur_total_glyphs = 0
var cur_pure_literal_count = 0
var cur_alph_len = 0

# variables for loading screen
var it = 0
var reps = 100

func level_and_dif(difficulty: int):
	var level = create_dif_lvl(difficulty)
	var specs = [GlobalVars.monCount, GlobalVars.max_spell_length, GlobalVars.spell_limit, SatSolver.SAT_assignment]
	return [level, cur_difficulty, specs]

var cur_difficulty = 0
# level creator
func create_dif_lvl(difficulty: int) -> String:
	var lvl_alph = GlobalVars.full_alphabet.substr(0, (int(difficulty/5) + 1)%12 + 1)
	GlobalVars.alphabet = lvl_alph
	GlobalVars.active_buttons(lvl_alph)
	var min_mons = 1
	var max_mons = 10
	reps = 100
	if (len(GlobalVars.alphabet) > 10):
		min_mons = 8
		reps = 100
		
	if (len(GlobalVars.alphabet) < 4):
		max_mons = 5
	
	var cur_dif = 0
	while(true):
		it += 1
		
		cur_mon_count = randi_range(min_mons,max_mons)
		var spell_modif = randi()%2
		if spell_modif <= 2:
			cur_max_spell_len_active = true
		
		lvl_str = gen_rnd_m_seed(cur_mon_count)
		cur_dif = eval_lvl(lvl_str)
		#print("this lvl is scored:" + str(cur_dif))
		cur_max_spell_len = cur_shortest_possible_spell
		update_best_vals()
		reset_cur_vars()
		
		if(it > 10):
			break
		
		
		if (abs(difficulty-cur_dif) < 10):
			break
	
	it = 0 
	while it < reps:
		it += 1
		#print(it)
		var mutated_lvl = mutate(difficulty - cur_dif, lvl_str, false)
		var mutated_dif = eval_lvl(mutated_lvl)
		cur_max_spell_len = min(cur_max_spell_len,12)
		cur_max_spell_len = max(cur_shortest_possible_spell, cur_max_spell_len)
		#print("after mutation:" + str(mutated_dif))
		#print(cur_indiv_scores)
		if abs(mutated_dif-difficulty) < abs(cur_dif-difficulty):
			lvl_str = mutated_lvl
			cur_dif = mutated_dif
			update_best_vals()
		if cur_dif == difficulty:
			break

	#print("It took "+ str(it) + " mutations to generate this level: " + lvl_str)
	#print("It has difficulty: "+ str(cur_dif) + ". It should have had: " + str(difficulty))
	#print(cur_indiv_scores)
	
	cur_difficulty = cur_dif
	
	GlobalVars.monCount = best_mon_count
	
	GlobalVars.max_spell_length = best_max_spell_len
	GlobalVars.spell_limit = best_max_spell_len_active
	
	SatSolver.SAT_assignment = best_shortest_solution
	reset_vars()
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
	best_total_glyphs = cur_total_glyphs
	best_total_glyphs = cur_total_glyphs
	best_alph_len = cur_alph_len 

func gen_rnd_m_seed(mon_count: int):
	var gen_seed = ""
	for mon in range(mon_count):
		var length = randi_range(1,3)
		# quick look up for runes already on mon, to avoid (A v A) monsters
		var cur_rune_dict = {}
		for i in range(length):
			#generate rune until you find unique rune for a monster
			while(true):
				var neg = randi()%GlobalVars.negation.length()
				var alph = randi()%GlobalVars.alphabet.length()
				var cur_rune =  str(neg) + '|' + str(alph)
				if !cur_rune_dict.has(cur_rune):
					cur_rune_dict.get_or_add(cur_rune)
					gen_seed +=  cur_rune + "]"
					break
		gen_seed += "."
	
	if(SatSolver._solvable(SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))):
		#print(gen_seed)
		GlobalVars.lvl_seed = gen_seed
		return gen_seed
	else:
		#print("unsolvable: " + SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))
		return gen_rnd_m_seed(mon_count)

var cur_indiv_scores = {
	"pl": null,
	"taut": null,
	"one": null,
	"mons": null,
	"spell": null
}
var max_indiv_scores = {
	"pl": null,
	"taut": null,
	"one": null,
	"mons": null,
	"spell": null
}
var min_indiv_scores = {
	"pl": null,
	"taut": null,
	"one": null,
	"mons": null,
	"spell": null
}


func get_score() -> int:
	var score = 0
	
	# score for pure literals
	var lit_sc = cur_alph_len - cur_pure_literal_count
	score += lit_sc
	cur_indiv_scores["pl"] = lit_sc
	min_indiv_scores["pl"] = 0
	max_indiv_scores["pl"] = 12
	
	# score for tautologies
	var taut_sc = -cur_tautology_count
	score += taut_sc
	cur_indiv_scores["taut"] = taut_sc
	min_indiv_scores["taut"] = -10
	max_indiv_scores["taut"] = 0
	
	# score for single glyph mons
	var sing_sc = -cur_single_glyph_mon_count
	score += sing_sc
	cur_indiv_scores["one"] = sing_sc
	min_indiv_scores["one"] = -10
	max_indiv_scores["one"] = 0
	
	# score for moncount
	var mon_sc = cur_mon_count*2.25
	score += mon_sc
	cur_indiv_scores["mons"] = mon_sc
	min_indiv_scores["mons"] = 2.25
	max_indiv_scores["mons"] = 22.5
	
	# score for spell-length
	var spell_sc = (cur_alph_len - abs(cur_alph_len/2 - cur_max_spell_len))*int(cur_max_spell_len_active)*2
	score += spell_sc
	cur_indiv_scores["spell"] = spell_sc
	min_indiv_scores["spell"] = 0
	max_indiv_scores["spell"] = 24
	
	return score

var cur_pure_literals = {}
func eval_pure_literals(lvl:String):
	create_overlap_dict(lvl)
	var pure_lit_count = 0
	for rune in cur_overlap_dictonary:
		var r_array = rune.split("")
		var opp_rune = "" + str(1-int(r_array[0])) + "|" + str(r_array[2])
		if !cur_overlap_dictonary.has(opp_rune):
			cur_pure_literals.get_or_add(rune, opp_rune)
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
		glyphs.erase("")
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
			var opp_glyph = glyph.split("|")
			opp_glyph[0] = str(1 - int(opp_glyph[0]))
			if !glyph_dict.has(opp_glyph):
				glyph_dict.get_or_add(glyph.split("|"))
			else:
				tautologies += 1
	
	# overlaps
	var overlap_count = 0
	for key in cur_overlap_dictonary.keys():
		overlap_count += cur_overlap_dictonary[key]
	
	#solutions
	cur_solution_count = eval_solution_count(lvl)
	cur_pure_literal_count = eval_pure_literals(lvl)
	cur_alph_len = eval_alph_len(lvl)
	cur_overlap_count = overlap_count
	cur_tautology_count = tautologies
	cur_total_glyphs = total_glyphs
	cur_mon_count = mon_count
	cur_single_glyph_mon_count = single_glyph_mons
	
	if cur_max_spell_len >= cur_alph_len:
		cur_max_spell_len_active = false
	
	return get_score()

func eval_alph_len(lvl: String):
	var alph = lvl.replace("1|", "")
	alph = alph.replace("0|", "")
	alph = alph.remove_chars(".")
	alph = alph.split("]")
	alph.erase("")
	var already_seen = []
	for el in alph:
		if !already_seen.has(el):
			already_seen.append(el)
	return len(already_seen)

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

# not used rn
func _eval_solution_count(lvl: String):
	var substrings = create_all_substrings(GlobalVars.translate_glyph_to_alph(GlobalVars.alphabet))
	var total_solutions = 0
	for element in substrings:
		var formula = GlobalVars.translate_glyph_to_alph(SatSolver.convert_seed_to_formula(lvl, SatSolver.form_intern))
		var sol_c =  SatSolver._solution_count(formula, element, "")
		total_solutions += sol_c[0]
		var glyph_count_sol = sol_c[1].replace(" ", "")
		glyph_count_sol = glyph_count_sol.replace("~", "")
		var glyph_count_cur = cur_shortest_solution.replace("ᛵ", "")
		glyph_count_cur = glyph_count_cur.replace(" ", "")
		if sol_c[0] != 0 and len(glyph_count_sol) < len(glyph_count_cur):
			cur_shortest_solution = GlobalVars.translate_alph_to_glyph(sol_c[1])
			cur_shortest_possible_spell = len(glyph_count_sol)
	return total_solutions

func eval_solution_count(lvl: String):
	var substrings = create_all_substrings(GlobalVars.translate_glyph_to_alph(GlobalVars.alphabet))
	#var total_solutions = 0
	for element in substrings:
		var formula = GlobalVars.translate_glyph_to_alph(SatSolver.convert_seed_to_formula(lvl, SatSolver.form_intern))
		var sol_c =  SatSolver._solution_count(formula, element, "")
		#total_solutions += sol_c[0]
		var glyph_count_sol = sol_c[1].replace(" ", "")
		glyph_count_sol = glyph_count_sol.replace("~", "")
		if sol_c[0] != 0:
			cur_shortest_solution = GlobalVars.translate_alph_to_glyph(sol_c[1])
			cur_shortest_possible_spell = len(glyph_count_sol)
			return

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
	result.sort_custom(sort_by_length)
	return result

func sort_by_length(s1: String, s2: String) -> bool:
	if len(s1) < len(s2):
		return true
	return false


func mutate(difficulty_modifier: int, lvl: String, add_mon_only: bool) -> String:
	var easier = true
	if difficulty_modifier > 0:
		easier = false
	
	var mons = lvl.split(".")
	mons.erase("")
	var new_lvl_seed = lvl_str
	cur_mon_count = len(mons)
	
	
	
	if len(mons) == 0:
		return lvl
	
	var rnd_key = randi()%5
	var max_i = cur_indiv_scores.keys()[rnd_key]
	
	if easier:
		for key in cur_indiv_scores.keys():
			if abs(cur_indiv_scores[key] - min_indiv_scores[key]) > abs(cur_indiv_scores[max_i] - min_indiv_scores[max_i]):
				max_i = key
		
		#add randomness
		var i = randi()%100
		if i > 80:
			rnd_key = randi()%5
			max_i = cur_indiv_scores.keys()[rnd_key]
		
		#adjust pure_literals
		if max_i == "pl":
			new_lvl_seed = _rem_rnd_glyph(mons)
		#adjust tautologies
		if max_i == "taut":
			if(cur_mon_count < 10):
				new_lvl_seed = _add_tautology(lvl)
		#adjust single glyph mons
		if max_i == "one":
			if(cur_mon_count < 10):
				#print(cur_mon_count)
				new_lvl_seed = _add_one_glyph_mon(lvl)
		#adjust mon count
		if max_i == "mons":
			if(cur_mon_count > 1):
				new_lvl_seed = _rem_rnd_mon(mons)
		#adjust spelllength
		if max_i == "spell":
			var prob = randi()%100
			if prob > 75:
				cur_max_spell_len_active = false
			else:
				cur_max_spell_len = min(cur_max_spell_len+1,12)
		#print("we mutated " + max_i)
	else:
		for key in cur_indiv_scores.keys():
			if abs(cur_indiv_scores[key] - max_indiv_scores[key]) > abs(cur_indiv_scores[max_i] - max_indiv_scores[max_i]):
				max_i = key
		
		
		
		#add randomness
		var i = randi()%100
		if max_i == "pl" or max_i == "spell":
			i += 40
		if i > 80:
			rnd_key = randi()%5
			max_i = cur_indiv_scores.keys()[rnd_key]
		
		if add_mon_only:
			max_i = "mons"
		
		#adjust pure_literals
		if max_i == "pl":
			new_lvl_seed = _rem_pure_literal(mons, lvl)
		#adjust tautologies
		if max_i == "taut":
			if(cur_mon_count > 1):
				new_lvl_seed = _rem_tautology(mons)
				new_lvl_seed = mutate(difficulty_modifier, new_lvl_seed, true)
		#adjust single glyph mons
		if max_i == "one":
			if(cur_mon_count > 1):
				new_lvl_seed = _rem_one_glyph_mon(mons, lvl)
				new_lvl_seed = mutate(difficulty_modifier, new_lvl_seed, true)
		#adjust mon count
		if max_i == "mons":
			if(cur_mon_count < 10):
				new_lvl_seed = _add_rnd_mon(lvl)
		#adjust spelllength
		if max_i == "spell":
			if !cur_max_spell_len_active:
				cur_max_spell_len_active = true
				cur_max_spell_len = cur_shortest_possible_spell
			elif cur_max_spell_len > cur_shortest_possible_spell:
				cur_max_spell_len = max(cur_shortest_possible_spell, cur_max_spell_len - 1)
			else:
				new_lvl_seed = _add_overlap(mons)
		#print("we mutated " + max_i)
	
	
	
	if SatSolver._solvable(SatSolver.convert_seed_to_formula(new_lvl_seed, SatSolver.form_intern)):
		return new_lvl_seed
	else:
		return lvl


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
		return lvl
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
		var cur_rune_dict = {}
		for i in range(length):
			while(true):
				var neg = randi()%GlobalVars.negation.length()
				var alph = randi()%GlobalVars.alphabet.length()
				var cur_rune =  str(neg) + '|' + str(alph)
				if !cur_rune_dict.has(cur_rune):
					cur_rune_dict.get_or_add(cur_rune)
					new_lvl_string +=  cur_rune + "]"
					break
		new_lvl_string += "."
		return new_lvl_string
	else:
		return lvl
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
				while(true):
					var neg = randi()%GlobalVars.negation.length()
					var alph = randi()%GlobalVars.alphabet.length()
					var cur_glyph = str(neg) + '|' + str(alph)
					if !mon_glyphs.has(cur_glyph):
						glyph_str +=  cur_glyph+ "]"
						break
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
				new_lvl_string += glyph_str + "."
			else:
				for glyph in mon_glyphs:
						glyph_str += glyph + "]"
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string
func _rem_pure_literal(monsters: Array, lvl: String) -> String:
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
			eval_pure_literals(lvl)
			if len(cur_pure_literals.keys()) > 0:
				var k = randi()%len(cur_pure_literals.keys())
				var pure_literal = cur_pure_literals.keys()[k]
				var opp_glyph = cur_pure_literals[pure_literal]
				if !mon_glyphs.has(opp_glyph):
					if len(mon_glyphs) < 3:
						for glyph in mon_glyphs:
							glyph_str += glyph + "]"
						glyph_str += opp_glyph + "]"
					else:
						for glyph in mon_glyphs:
							if l == override_pos:
								glyph_str += opp_glyph + "]"
							else:
								glyph_str += glyph + "]"
							l += 1
					new_lvl_string += glyph_str + "."
				else:
					for glyph in mon_glyphs:
							glyph_str += glyph + "]"
					new_lvl_string += glyph_str + "."
			else:
				for glyph in mon_glyphs:
							glyph_str += glyph + "]"
				new_lvl_string += glyph_str + "."
		else:
			new_lvl_string += str(mon) + "."
		j += 1
	return new_lvl_string


func reset_vars() -> void:
	best_mon_count = 0
	best_max_spell_len = 12
	best_max_spell_len_active = false
	best_tautology_count = 0
	best_max_glyphs_per_mon = 0
	best_single_glyph_mon_count = 0
	best_overlap_dictonary = {}
	best_overlap_count = 0
	best_solution_count =  0
	best_shortest_possible_spell = 12
	best_shortest_solution = "ABCDEFGHIJKL"
	best_total_glyphs = 0
	best_pure_literals = 0
	best_alph_len = 0
	reset_cur_vars()

func reset_cur_vars() -> void:
	cur_mon_count = 0
	cur_max_spell_len = 12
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
	cur_pure_literal_count = 0
	cur_alph_len = 0
	cur_pure_literals = {}
