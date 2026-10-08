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
	1: "Now that you know how to defeat one monster, let's try multiple.",
	2: "The same rules apply: Use a glyph on the monsters body in your spell to defeat it.",
	3: "Since we want to defeat all three of these monsters at once, 
	make sure to include atleast one glyph per monster.",
	4: "Remember that 'ᛵ' is part of the glyph. 
	If the monster has 'ᛵᚠ' on its body, 'ᚠ' will not defeat it."
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/4"
	
	i += 1
	if i > 4:
		i = 1
