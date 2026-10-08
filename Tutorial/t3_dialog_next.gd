extends TextureButton
'''
Welcome to [SAT game]!
In this tutorial you will learn all game mechanics that you need to know.
If you wish to skip ahead or quit the tutorial at any point use one of the provided buttons.
'''
@export var text_box: Label
@export var numbering: Label
@export var highlight: Panel

var i = 2
var explanation = {
	1: "You may encounter monsters that have more than one glyph on their body.",
	2: "In this case you DO NOT need to include all of them in your spell.
	But you can. As long as at least one of them is included, the monster will desaturate.",
	3: "You can choose which of the glyphs best fits with the rest of your spell."
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/3"
	
	i += 1
	if i > 3:
		i = 1
