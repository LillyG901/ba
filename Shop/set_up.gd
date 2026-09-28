extends Control

func _ready() -> void:
	var hats = get_tree().get_nodes_in_group("hat_buttons")
	var i = 0
	for hat_state in GlobalVars.hatArray:
		print(hat_state)
		hats[i].set_state_value(hat_state)
		i += 1
