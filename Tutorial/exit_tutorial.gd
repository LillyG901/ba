extends TextureButton

func _pressed() -> void:
	GlobalVars.tutorial_mode = false
	get_tree().change_scene_to_file("res://UI/Homescreen/main_menu.tscn")
