extends Node

var SAT_assignment = ""
var form_intern = {"and": ",",
					"or": "|",
				   "p_o": "",
				   "p_c": ""}
var form_display = {"and": " ∧ ",
					 "or": " ∨ ",
					"p_o": "(",
					"p_c": ")"}


func convert_seed_to_formula(seed_str: String, dict: Dictionary):
	var formula = ""
	var clauses = seed_str.split(".")
	for clause in clauses:
		var literals = GlobalVars.removeEmptyFromArray(clause.split("]"))
		var lonely = literals.size() == 1
		if !lonely:
			formula += dict["p_o"]
		for literal in literals:
			var symbols = literal.split("|")
			if (int(symbols[0]) == 0):
				formula += GlobalVars.negation[int(symbols[0])] + GlobalVars.alphabet[int(symbols[1])]
			else:
				formula += GlobalVars.alphabet.split("")[int(symbols[1])]
			formula += dict["or"]
		formula = formula.trim_suffix(dict["or"])
		if !lonely:
			formula += dict["p_c"]
		formula += dict["and"]
	
	formula = formula.replace("()", "")
	formula = formula.trim_suffix(dict["and"])
	formula = formula.trim_suffix(dict["and"])
	return formula


func _solvable(form: String) -> bool:
	var alph = GlobalVars.translate_glyph_to_alph(GlobalVars.alphabet)
	alph += "%"
	# print(alph)
	return _solve(GlobalVars.translate_glyph_to_alph(form), alph, "")

# formula format: A ^ (B v ~C) -> A,B|~C
func _solve(formula: String, alphabet: String, solution: String) -> bool:
	if(formula == ""):
		SAT_assignment = GlobalVars.translate_alph_to_glyph(solution)
		# print(SAT_assignment)
		return true
	
	var curLetter = alphabet[0]
	alphabet = alphabet.remove_char(curLetter.to_ascii_buffer()[0])
	
	var formula_true = formula.replace(curLetter, "+")
	formula_true = formula_true.replace("~+", "-")
	
	var formula_false = formula.replace(curLetter, "-")
	formula_false = formula_false.replace("~-", "+")
	
	var f_true_shortened = _clause_eval(formula_true)
	var f_false_shortened = _clause_eval(formula_false)
	
	if (f_true_shortened == "FALSE" && f_false_shortened == "FALSE"):
		return false
	elif (f_true_shortened == "FALSE"):
		return _solve(f_false_shortened, alphabet, solution + "~" + curLetter + " ")
	elif (f_false_shortened == "FALSE"):
		return _solve(f_true_shortened, alphabet, solution + curLetter+ " ")
	else:
		return (_solve(f_true_shortened, alphabet, solution + curLetter+ " ") || 
		_solve(f_false_shortened, alphabet, solution + "~" + curLetter+ " "))


func _clause_eval(formula: String) -> String:
		var clauses = formula.split(",")
		var f_shortened = ""
		for clause in clauses:
			if clause.contains("+"):
				continue
			elif clause.contains("-"):
				if (clause == "-"):
					return "FALSE"
				elif clause.contains("-|"):
					clause = clause.replace("-|", "")
				if(clause.contains("|-")):
					clause = clause.replace("|-", "")
				f_shortened += clause + ","
			else:
				f_shortened += clause + ","
		
		f_shortened = f_shortened.trim_suffix(",")
		return f_shortened
func _sent_to_abc(sentence: String):
	var alph = ""
	sentence = sentence.remove_char(",".to_ascii_buffer()[0])
	sentence = sentence.remove_char("|".to_ascii_buffer()[0])
	sentence = sentence.remove_char("~".to_ascii_buffer()[0])
	
	for letter in sentence:
		if !alph.contains(letter):
			alph += letter
	return alph



func _solution_count(formula: String, alphabet: String, solution: String):
	if(formula == ""):
		return [pow(2,len(alphabet)), solution]
	elif(alphabet == ""):
		return [0, "ABCDEFGHIJKL"]
	
	var curLetter = alphabet[0]
	alphabet = alphabet.remove_char(curLetter.to_ascii_buffer()[0])
	
	var formula_true = formula.replace(curLetter, "+")
	formula_true = formula_true.replace("~+", "-")
	
	var formula_false = formula.replace(curLetter, "-")
	formula_false = formula_false.replace("~-", "+")
	
	var f_true_shortened = _clause_eval(formula_true)
	var f_false_shortened = _clause_eval(formula_false)
	
	if (f_true_shortened == "FALSE" && f_false_shortened == "FALSE"):
		return [0, "ABCDEFGHIJKL"]
	elif (f_true_shortened == "FALSE"):
		return _solution_count(f_false_shortened, alphabet, solution + "~" + curLetter + " ")
	elif (f_false_shortened == "FALSE"):
		return _solution_count(f_true_shortened, alphabet, solution + curLetter+ " ")
	else:
		var sol_array = [0, "ABCDEFGHIJKL"]
		var sol_left = _solution_count(f_true_shortened, alphabet, solution + curLetter+ " ")
		var sol_right = _solution_count(f_false_shortened, alphabet, solution + "~" + curLetter+ " ")
		
		sol_array[0] =  sol_left[0] + sol_right[0]
		
		if sol_left[0] != 0:
			if sol_right[0] != 0:
				if len(sol_left[1]) < len(sol_right[1]):
					sol_array[1] = sol_left[1]
				else:
					sol_array[1] = sol_right[1]
			else:
				sol_array[1] = sol_left[1]
		else:
			sol_array[1] = sol_right[1]
		
		
		return sol_array
