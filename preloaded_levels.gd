extends Node

var level_bank = {}

func fill_level_bank():
	for i in range(1,51):
		print("generating level " + str(i))
		generate_x_dif_levels(10, i)
	return level_bank




func generate_x_dif_levels(x: int, dif: int):
	for i in range(x):
		var level_and_dif = DifLvL.level_and_dif(dif)
		var level = level_and_dif[0]
		var difficulty = level_and_dif[1]
		if difficulty > 50:
			difficulty = 50
		if(level_bank.has(difficulty)):
			if !level_bank[difficulty].has(level):
				level_bank[difficulty].append(level)
		else:
			level_bank.get_or_add(difficulty, [level])
