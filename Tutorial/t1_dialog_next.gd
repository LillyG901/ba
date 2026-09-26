extends Button
'''
Welcome to [SAT game]!
In this tutorial you will learn all game mechanics that you need to know.
If you wish to skip ahead or quit the tutorial at any point use one of the provided buttons.
'''
@export var text_box: Label
@export var panel: PopupPanel

var i = 2
var explanation = {
	1: "Welcome Mage! I'm here to train you on how we keep our kingdom safe.",
	2: "We are often overrun by monsters that can only be defeated with magic.",
	3: "To defeat a monster you must create a spell that contains the glyph on its body.",
	4: "Use the buttons over here to create your spell.
	You can see the spell you've written in the white box. 
	Pressing a button once adds the glyph to your spell.
	Pressing it again removes it.
	Try it!
	",
	5: "Adding one glyph also stops you from being able to add its opposite to the spell.",
	6: "When you're done creating your spell you can cast it using the wand.",
	7: "That's all you need to know to beat this level. Try it!"
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	
	if i == 3:
		#highlight monster glyph
		get_tree().call_group("Mobs", "highlight_runes")
		await get_tree().create_timer(0.7).timeout
		get_tree().call_group("Mobs", "remove_highlight")
		var x = 0
		
	
	
	i += 1

	
	
	if i > 7:
		i = 1
	return
