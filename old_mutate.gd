extends Node
# not used rn
'func get_score() -> int:
	var score = 0
	var alphabet_length = len(GlobalVars.alphabet)
	
	# range 1-20, all monster related attributes
	score += (cur_mon_count - (cur_tautology_count + cur_single_glyph_mon_count)*10)*3 
	
	# range 0-10, alphabet 
	var pl_count = cur_pure_literals
	score += (alphabet_length - 2 - pl_count)
	

	# range 0-11, spell-length related attributes
	score += ((alphabet_length-1) - (cur_max_spell_len - cur_shortest_possible_spell))*int(cur_max_spell_len_active)
	
	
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
	score += (10%GlobalVars.curLevel)*(1-solution_percent)
	#print("+solutions_score" + str(score))
	
	#if cur_tautology_count == 0 and cur_single_glyph_mon_count == 0 and pl_count == 0:
	#	score += 10
	
	if cur_tautology_count == 0:
		score += 3
	
	if cur_single_glyph_mon_count == 0:
		score += 3
	
	if pl_count == 0:
		score += 4
	
	return score'


'''func mutate(difficulty_modifier: int, lvl: String) -> String:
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
			cur_max_glyphs_per_mon = max(best_shortest_possible_spell + 2,12)
	elif prob < 75:
		new_lvl_str = _rem_one_glyph_mon(mons)
	else:
		if(best_shortest_possible_spell > best_max_glyphs_per_mon):
			cur_max_glyphs_per_mon = best_max_glyphs_per_mon - 1
	return new_lvl_str


		
		
		'''
