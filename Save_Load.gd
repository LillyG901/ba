extends Node

func _ready() -> void:
	state_load()

func save():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	
	var hatStringArray = []
	for hat in GlobalVars.curHat:
		if hat:
			var hatStr = str(hat)
			hatStr = hatStr.split(")")[0]
			hatStr = hatStr.remove_chars('(')
			hat = hatStr
			hatStringArray.append(hat)
	
	var save_data = {
		"pointTotal": GlobalVars.pointTotal,
		"last_lvl_points": GlobalVars.last_lvl_points,
		"points_for_lvl_up": GlobalVars.points_for_lvl_up,
		"curCoins": GlobalVars.curCoins,
		"curLevel": GlobalVars.curLevel,
		"curHats": hatStringArray,
		"hatArray": GlobalVars.hatArray,
		"streak": GlobalVars.streak
	}
	
	var json_string = JSON.stringify(save_data)
	save_file.store_line(json_string)
	return


func state_load():
	if not FileAccess.file_exists("user://savegame.save"):
		return # Error! We don't have a save to load.
	
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()

		# Creates the helper class to interact with JSON.
		var json = JSON.new()

		# Check if there is any error while parsing the JSON string, skip in case of failure.
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue

		# Get the data from the JSON object.
		var save_data = json.data
		
		GlobalVars.curCoins = int(save_data["curCoins"])
		GlobalVars.curLevel = int(save_data["curLevel"])
		GlobalVars.pointTotal = int(save_data["pointTotal"])
		GlobalVars.points_for_lvl_up = int(save_data["points_for_lvl_up"])
		GlobalVars.last_lvl_points = int(save_data["last_lvl_points"])
		var strHats = Array(save_data["curHats"])
		for strHat in strHats:
			if strHat:
				var hat = load(strHat)
				if not hat in GlobalVars.curHat:
					GlobalVars.curHat.append(hat)
		GlobalVars.hatArray = save_data["hatArray"]
		#GlobalVars.streak = float(save_data["streak"])
	
	
	return
