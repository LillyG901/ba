extends Node2D
var dead = false

func kill_monster():
	var runeText = get_node("MonsterSprite/Runes")
	var translated_text = GlobalVars.translate_glyph_to_alph(runeText.text)
	var ownRunes = GlobalVars.removeEmptyFromArray(translated_text.split(" "))

	#killed by spells
	
	for oR in ownRunes:
		if GlobalVars.spellMap[oR] == 1:
			runeText.text = runeText.text.replace(GlobalVars.translate_alph_to_glyph(oR), "[color=#f43b4e]" + GlobalVars.translate_alph_to_glyph(oR) + "[/color]")
			if !dead:
				die()
	
	#killed for being a tautology
	for i in range(len(ownRunes)):
		for j in range(1,len(ownRunes)):
			if ownRunes[i] == "~"+ownRunes[j] || "~"+ownRunes[i] == ownRunes[j]:
				runeText.text = runeText.text.replace(GlobalVars.translate_alph_to_glyph(ownRunes[i]), "[color=#3b77f4]" + GlobalVars.translate_alph_to_glyph(ownRunes[i]) + "[/color]")
				runeText.text = runeText.text.replace(GlobalVars.translate_alph_to_glyph(ownRunes[j]), "[color=#3b77f4]" + GlobalVars.translate_alph_to_glyph(ownRunes[j]) + "[/color]")
				if !dead:
					die()
	
	runeText.text = runeText.text.replace("ᛵ[color=#f43b4e]","[color=#f43b4e]ᛵ")
	runeText.text = runeText.text.replace("ᛵ[color=#3b77f4]","[color=#3b77f4]ᛵ")
var uncolored_text = ""
func highlight_runes():
	var runeText = get_node("MonsterSprite/Runes")
	uncolored_text = runeText.text
	runeText.text = runeText.text.replace(runeText.text,"[color=#00FFF2]" +  runeText.text  + "[/color]")

func remove_highlight():
	var runeText = get_node("MonsterSprite/Runes")
	runeText.text = runeText.text.replace(runeText.text, uncolored_text)

@export var dead_slime: Sprite2D
@export var alive_slime: Sprite2D

func _ready() -> void:
	alive_slime.show()
	dead_slime.hide()

func die():
	GlobalVars.killCount += 1
	var anim_player = get_node("Slime/AnimationPlayer")
	var anim_player2 = get_node("Slime/dead/AnimationPlayer")
	alive_slime.hide()
	dead_slime.show()
	anim_player.play("death")
	anim_player2.play("dead_hat")
	dead = true
