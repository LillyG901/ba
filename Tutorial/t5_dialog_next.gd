extends TextureButton

@export var text_box: Label
@export var numbering: Label
@export var highlight: Panel

var i = 2
var explanation = {
	1: "Sometimes you may encounter monsters that have a glyph AND its opposite on their body.",
	2: "Such a monster is called a tautology.",
	3: "These monsters will always be defeated, no matter your spell.",
	4: "You may even leave the spell entirely blank if all monsters are tautologies."
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/4"
	
	i += 1
	if i > 4:
		i = 1
