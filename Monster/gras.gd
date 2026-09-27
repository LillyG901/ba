extends Sprite2D

func _ready() -> void:
	var i = randi()%8
	self.frame = i
