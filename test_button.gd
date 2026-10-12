extends Button

var test_seed = "1|0]1|1].1|0]1|2]."

func _pressed() -> void:
	var alph = "ABCDEFGHIJ"
	print(eval_solution_count(alph))
	print("spell: " + cur_shortest_solution)
	print("spelllength: " + str(cur_shortest_possible_spell))


var cur_shortest_possible_spell = 12

var cur_shortest_solution = "ABCDEFGHIJKL"
# X eval solCount
## if max_spell length: set minimum
func eval_solution_count(alphabet: String):
	var substrings = create_all_substrings(alphabet)
	var total_solutions = 0
	for element in substrings:
		var formula = GlobalVars.translate_glyph_to_alph(SatSolver.convert_seed_to_formula(test_seed, SatSolver.form_intern))
		var sol_c =  SatSolver._solution_count(formula, element, "")
		total_solutions += sol_c[0]
		if len(sol_c[1]) < len(cur_shortest_solution):
			cur_shortest_solution = sol_c[1]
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
