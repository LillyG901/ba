extends Label

func _process(_delta: float) -> void:
	var points =  GlobalVars.star_count*10 + 10
	var word = "gained "
	var coin_text = " and " + str(GlobalVars.star_count) + "⍟"
	if !GlobalVars.won: 
		points = 10
		word = "lost "
		coin_text = ""
	
	text = "You " + word + str(points) + " points" + coin_text
