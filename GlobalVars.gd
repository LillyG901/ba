extends Node

var won = true
var tutorial_mode = false
var notepad_hidden = false
var streak = 0

var spell = ""
var spellMap = { "A": 0, "~A": 0, 
				 "B": 0, "~B": 0,
				 "C": 0, "~C": 0,
				 "D": 0, "~D": 0, 
				 "E": 0, "~E": 0,
				 "F": 0, "~F": 0,
				 "G": 0, "~G": 0, 
				 "H": 0, "~H": 0,
				 "I": 0, "~I": 0,
				 "J": 0, "~J": 0, 
				 "K": 0, "~K": 0,
				 "L": 0, "~L": 0,
				}

var curLevel = 1
var pointTotal = 0
# this variable accounts for how many points were had before the last lvl up
## needed for progress bar
var last_lvl_points = 0
var points_for_lvl_up = 100

var curCoins = 0
var curHat = [null]
var hatArray = '0000'

var timer_frozen = false
var monCount = 10
var killCount = 0

## points
# 3 stars per level = max
var star_count = 3
# what time equates to which star (default values, changed by level manager)
var star_value = { 3 : 30,
				   2 : 60,
				   1 : 90,
				   0 : 120}

func spell_to_map():
	var inputRunes = removeEmptyFromArray(GlobalVars.spell.split(" "))
	for token in inputRunes:
		spellMap[token] = 1

func removeEmptyFromArray(a: Array) -> Array:
	var newA = []
	for element in a:
		if element == "":
			continue
		else:
			newA.append(element)
	return newA

func level_up():
	curLevel += 1
	
	# some new point goal
	last_lvl_points = points_for_lvl_up
	points_for_lvl_up += 100
	
	#potentially adjust star times
	
	#add in new difficulty

# monster generation
var gen_monsters_randomly = true
#0|5]0|11]0|11].1|5].0|3]1|6]0|7].1|11]1|0]0|6].0|6]0|2].
var lvl_seed = '1|1]1|1]0|1].1|0]0|0]1|1].0|0]1|1].'
var negation = 'ᛵ '

var max_spell_length = 12
var alphabet = 'ᚠᚣᚭᚱᚻᛃᛉᛋᛗᛝᛮᛱ'
var full_alphabet = 'ᚠᚣᚭᚱᚻᛃᛉᛋᛗᛝᛮᛱ'
func gen_monster_string():
	if gen_monsters_randomly:
		return gen_rnd_m_string()
	else:
		return gen_seed_m_string(lvl_seed)
	
func gen_rnd_m_string():
	var gen_seed = ""
	var runes = ""
	var monsters = get_tree().get_nodes_in_group("Mobs")
	for mon in monsters:
		var curRunes = ""
		var length = randi_range(1,3)
		for i in range(length):
			var neg = randi()%negation.length()
			var alph = randi()%alphabet.length()
			curRunes += negation[neg] + alphabet[alph]
			if i < length-1:
				curRunes +=  " "
			runes += curRunes
			gen_seed += str(neg) + '|' + str(alph) + "]"
		var lbl = mon.find_child("Runes")
		lbl.text = curRunes
		gen_seed += "."
	
	if(SatSolver._solvable(SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))):
		print(seed)
		GlobalVars.lvl_seed = gen_seed
		#print(SatSolver.convert_seed_to_formula(seed, SatSolver.form_intern))
		#print(SatSolver.convert_seed_to_formula(seed, SatSolver.form_display))
		return runes
	else:
		print("unsolvable: " + SatSolver.convert_seed_to_formula(gen_seed, SatSolver.form_intern))
		return gen_rnd_m_string()

func gen_seed_m_string (input_seed: String):
	var runes = ""
	var monsters = get_tree().get_nodes_in_group("Mobs")
	var runeSets = input_seed.split(".")
	var i = 0
	for mon in monsters:
		var runeSet = removeEmptyFromArray(runeSets[i].split("]"))
		var curRunes = ""
		for rune in runeSet:
			var runeParts = rune.split("|")
			curRunes += negation[int(runeParts[0])] + alphabet[int(runeParts[1])] + " "
		curRunes.trim_suffix(" ")
		var lbl = mon.find_child("Runes")
		lbl.text = curRunes
		i += 1
	
	return runes

func active_buttons(glyphs: String):
	var alph = translate_glyph_to_alph(full_alphabet)
	var inactive = alph.remove_chars(translate_glyph_to_alph(glyphs))
	await get_tree().create_timer(0.01).timeout
	var buttons = get_tree().get_nodes_in_group("Buttons")

	for letter in alph:
		var node = find_node_in_array(letter, buttons)
		if node:
			if letter in inactive:
				node.hide()
			else:
				node.show()
	
func find_node_in_array(node_name: String, array: Array):
	for node in array:
		if node.name == node_name:
			return node
	return null


var glyph_to_alph = { 
	"ᚠ": "A",
	"ᚣ": "B",
	"ᚭ": "C",
	"ᚱ": "D",
	"ᚻ": "E",
	"ᛃ": "F",
	"ᛉ": "G",
	"ᛋ": "H",
	"ᛗ": "I",
	"ᛝ": "J",
	"ᛮ": "K",
	"ᛱ": "L",
	" ": " ",
	"ᛵ": "~",
	",": ",",
	"|": "|",
	"[": "[",
	"]": "]"
	}
	
var alph_to_glyph = { 
	"A": "ᚠ",
	"B": "ᚣ",
	"C": "ᚭ",
	"D": "ᚱ",
	"E": "ᚻ",
	"F": "ᛃ",
	"G": "ᛉ",
	"H": "ᛋ",
	"I": "ᛗ",
	"J": "ᛝ",
	"K": "ᛮ",
	"L": "ᛱ",
	" ": " ",
	"~": "ᛵ",
	",": ",",
	"|": "|",
	"[": "[",
	"]": "]"
	}

func translate_glyph_to_alph(glyphs: String) -> String:
	var alph_spell = ""
	for glyph in glyphs:
		alph_spell += glyph_to_alph[glyph]
	return alph_spell

func translate_alph_to_glyph(alph: String) -> String:
	var glyph_spell = ""
	for letter in alph:
		glyph_spell += alph_to_glyph[letter]
	return glyph_spell

func reset_vars():
	# reset level end if previous round happend
	timer_frozen = false
	
	# reset spellmap
	spellMap = {   "A": 0, "~A": 0, 
				 			  "B": 0, "~B": 0,
				 			  "C": 0, "~C": 0,
				 			  "D": 0, "~D": 0, 
				 			  "E": 0, "~E": 0,
				 			  "F": 0, "~F": 0,
				 			  "G": 0, "~G": 0, 
				 			  "H": 0, "~H": 0,
				 			  "I": 0, "~I": 0,
				 			  "J": 0, "~J": 0, 
				 			  "K": 0, "~K": 0,
				 			  "L": 0, "~L": 0,
							}
	gen_monsters_randomly = true
	notepad_hidden = false
	max_spell_length = 12
	
