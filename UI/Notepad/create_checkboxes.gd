extends Control
@export var box_scene: PackedScene


func _ready() -> void:
	await get_tree().create_timer(0.1).timeout
	var x = 0
	for i in range(GlobalVars.letter_count):
		var checkbox = box_scene.instantiate()
		checkbox.position = Vector2(x, 0)
		x += 20
		add_child(checkbox)
