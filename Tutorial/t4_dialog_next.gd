extends TextureButton

@export var text_box: Label
@export var numbering: Label
@export var highlight: Panel

var i = 2
var explanation = {
	1: "Some days the air is thin and you need to save your breath.",
	2: "On those occasions you need to keep your spell as short as possible.",
	3: "The maximum number of glyphs you can say is shown here.",
	4: "If this number is smaller than the number of monsters present, you will need 
	to pay close attention to their glyphs.",
	5: "Maybe you can defeat multiple monsters at once by cleverly exploiting shared weaknesses."
}



func _pressed() -> void:
	
	text_box.text = explanation[i]
	numbering.text = str(i) + "/5"
	
	if i == 3:
		#highlight spell_size
		highlight.size = Vector2(210,33)
		highlight.position = Vector2(90, 181)
		highlight.show()
	if i == 4:
		#remove highlight
		highlight.hide()
	
	
	i += 1
	if i > 5:
		i = 1
