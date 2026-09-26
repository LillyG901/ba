extends Sprite2D

func _ready() -> void:
	var r = randf()
	var g = randf()
	var b = randf()
	
	self_modulate = Color(r, g, b, 1.0)
	
