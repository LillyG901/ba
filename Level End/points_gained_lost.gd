extends RichTextLabel
@onready var animations = $stardisplay/AnimationPlayer

func _ready() -> void:
	await get_tree().create_timer(0.1).timeout
	
	var points =  int(GlobalVars.star_count*10*GlobalVars.streak) + 10
	var sign = "+"
	var coin_text = " and " + str(GlobalVars.star_count) + "⍟"
	
	if GlobalVars.won and GlobalVars.star_count >= 1:
		animations.play("star")
	
	if !GlobalVars.campaign_mode:
		if !GlobalVars.won: 
			points = 10
			sign = "-"
			coin_text = ""
		text = sign + str(points) + " points" + coin_text + "\n"

var next_star_to_animate  = 2

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	
	if GlobalVars.star_count >= next_star_to_animate:
		animations.play("star" + str(next_star_to_animate))
	
	next_star_to_animate += 1
