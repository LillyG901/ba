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
	1: "Welcome Mage! I'm here to train you on how we keep our kingdom safe.",
	2: "We are often overrun by monsters that can only be defeated with magic.
	If you successfully defeat a monster it will turn grey. We call this desaturation.",
	3: "To defeat a monster you must create a spell that contains the glyph on its body.",
	4: "Use the buttons over here to create your spell.",
	5: "You can see the spell you've written in the white box.",
	6: "Pressing a button once adds the glyph to your spell.
		Pressing it again removes it.
		Adding a glyph stops you from being able to add its opposite (with/without ᛵ) to the spell.",
	7: "When you're done creating your spell you can cast it using the wand.",
	8: "That's all you need to know to beat this level. Try it!"
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/8"
	
	if i == 3:
		#highlight monster glyph
		get_tree().call_group("Mobs", "highlight_runes")
		var x = 0
	if i == 4:
		get_tree().call_group("Mobs", "remove_highlight")
		#highlight buttons
		highlight.size = Vector2(233,51)
		highlight.position = Vector2(80, 341)
		highlight.show()
		var x = 0
	if i == 5:
		#highlight white box
		highlight.size = Vector2(233,91)
		highlight.position = Vector2(26, 222)
		var x = 0
	if i == 6:
		highlight.hide()
		#fake press/unpress a button?
		var x = 0
	if i == 7:
		#highlight wand
		highlight.size = Vector2(90,90)
		highlight.position = Vector2(282, 222)
		highlight.show()
		var x = 0
	if i == 8:
		#remove highlight
		highlight.hide()
		var x = 0
	
	i += 1
	if i > 8:
		# close panels
		i = 1
