extends TextureButton

@export var text_def: Texture
@export var text_check = Texture
@export var text_cross = Texture



func _pressed() -> void:
	if(self.texture_normal == text_def):
		self.texture_normal = text_check
	elif (self.texture_normal == text_check):
		self.texture_normal = text_cross
	else:
		self.texture_normal = text_def
