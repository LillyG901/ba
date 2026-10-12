extends Node2D

#0|5]0|11]1|11].1|5].0|3]1|6]0|7].1|11]1|0]0|6].1|2]0|2].
var test_seed = "1|0]1|1].1|0]1|2]."
var cur_overlap_dictonary = {}

#func _ready() -> void:
	#print(SatSolver._solution_count("A|B,A|C", "ABC", ""))
	#var alph = "ABCD"
	#print(eval_solution_count(alph))



func eval_solution_count(alphabet: String):
	var substrings = create_all_substrings(alphabet)
	var total_solutions = 0
	for element in substrings:
		var formula = GlobalVars.translate_glyph_to_alph(SatSolver.convert_seed_to_formula(test_seed, SatSolver.form_intern))
		total_solutions += SatSolver._solution_count(formula, element, "")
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





func mutate(difficulty_modifier: int) -> String:
	var mons = test_seed.split(".")
	mons.erase("")
	#for i in range(5):
		#print(_rem_overlap(mons))
	return ""
	
