extends TextureButton

@export var text_box: Label
@export var numbering: Label
@export var highlight: Panel

var i = 2
var explanation = {
	1: "Now that you understand the basics of this job, we can have a look at the other tools we have.",
	2: "Up here we can see our progress in protecting the kingdom. When you beat a set of monsters you will be paid in coins and experience points.",
	3: "If you accumulate enough experience to meet the upper threshold, you will gain a level and be allowed to fight monster groups that are more difficult to defeat.",
	4: "But be careful! Failing to defeat a set of monsters costs you experience and may get you demoted to a lower level, if you fall below the minimum threshold.",
	5: "You can see how quick you were in defeating your monsters over here. Time is a valuable resource when it comes to protecting lives.",
	6: "Therefore being fast and correct is your goal. The faster you are,the more stars you get! More stars mean more points and more coins.",
	7: "If you want to know how fast you should be, you can check the star-conditions up here.",
	8: "If you defeat multiple sets of monsters in a row you will gain experience more quickly. Finishing up a regular level will show you the streak multiplier that you gained.",
	9: "Lastly: This down here is for you to take notes. Keeping in mind which monsters are already covered in your spell can get hard, when there's many of them.",
	10: "The left side shows all glyphs that you could use in your spell, the right shows the monsters.",
	11: "One monster is always represented within a set of brackets.",
	12: "The '∨' in the brackets can be read as 'or'. It means you can use this glyph OR the next one. Including multiple of the glyphs is also fine.",
	13: "The '∧' outside of the brackets can be read as 'and'. It means you have to defeat this monster AND the next one.",
	14: "Clicking on a box below a glyph or monster changes its apperance: The empty box is for any glyph not used in your spell and any monster that you have not considered yet.",
	15: "The '✓' symbolizes that you want to include the glyph as is in your spell and that a monster is defeated with your current set up. ",
	16: "You can use the 'x' to symbolize a glyphs opposite being used and for monsters that you do not defeat with your spell.",
	17: "You can add as many rows as you like to compare different ideas for spells you might have.",
	18: "But since this is a tool that is meant to help you and includes no automation, you can use it however is best for you.",
	19: "If you don't want to use it at all or you need more space for your spell ideas, you can drag this bar down/up to make the notepad take up less/more space.",
	20: "That's all you need to know. Good luck!"
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/20"
	
	if i == 2:
		#highlight progress bar UI
		highlight.size = Vector2(387,93)
		highlight.position = Vector2(2, 0)
		highlight.show()
	if i == 3:
		#highlight progress bar upper threshold
		highlight.size = Vector2(136,25)
		highlight.position = Vector2(122, 52)
	if i == 4:
		highlight.hide()
	if i == 5:
		#highlight timer
		highlight.size = Vector2(226,32)
		highlight.position = Vector2(896, 0)
		highlight.show()
	if i == 7:
		#highlight star-condition
		highlight.size = Vector2(32,32)
		highlight.position = Vector2(1119, 0)
	if i == 8:
		#remove highlight
		highlight.hide()
	if i == 9:
		#highlight notepad
		highlight.size = Vector2(1151,108)
		highlight.position = Vector2(0, 540)
		highlight.show()
	if i == 10:
		#highlight notepad_text
		highlight.size = Vector2(366,22)
		highlight.position = Vector2(6, 542)
	if i == 11:
		#highlight brackets and corresponding monster
		var mon = get_tree().get_first_node_in_group("Mobs")
		mon.highlight_runes()
		highlight.size = Vector2(58,22)
		highlight.position = Vector2(117, 542)
	if i == 12:
		#highlight or
		var mon = get_tree().get_first_node_in_group("Mobs")
		mon.remove_highlight()
		highlight.size = Vector2(15,22)
		highlight.position = Vector2(139, 542)
	if i == 13:
		#highlight and
		highlight.size = Vector2(15,22)
		highlight.position = Vector2(194, 542)
	if i == 14:
		#highlight checkbox
		highlight.size = Vector2(30,30)
		highlight.position = Vector2(8, 565)
		#maybe click?
	if i == 17:
		#highlight add rows
		highlight.size = Vector2(89,30)
		highlight.position = Vector2(103, 591)
	if i == 18:
		#remove highlight
		highlight.hide()
	if i == 19:
		#highlight notepad handle
		highlight.size = Vector2(257,31)
		highlight.position = Vector2(449, 510)
		highlight.show()
	if i == 20:
		#remove highlight
		highlight.hide()
	
	
	
	
	i += 1
	if i > 20:
		i = 1
