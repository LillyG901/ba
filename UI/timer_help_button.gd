extends TextureButton

@onready var help_text = $Panel
@onready var help_label = $Panel/CenterContainer/Label

func _pressed() -> void:
	if help_text.visible:
		help_text.hide()
	else:
		help_text.show()

func format_time(time: int):
	var minutes = time / 60
	var seconds = fmod(time, 60)
	var milliseconds = fmod(time, 1) * 100
	
	return "%02d:%02d:%02d" % [minutes, seconds, milliseconds]



func _ready() -> void:
	help_label.text = "< " + format_time(GlobalVars.star_value[3]) + " ★★★ 
	< " + format_time(GlobalVars.star_value[2]) + " ★★
	< " + format_time(GlobalVars.star_value[1]) + " ★"
