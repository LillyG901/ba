extends RichTextLabel

func _ready() -> void:
	self.text += GlobalVars.translate_alph_to_glyph(GlobalVars.spell)
