extends RichTextLabel

var time_elapsed = 00.0
var stars = "★★★"

func _process(delta: float) -> void:
	if !GlobalVars.timer_frozen:
		time_elapsed += delta #*10
		self.text = "Timer: " + _format_seconds(time_elapsed, true) + " "  + stars
	


func _format_seconds(time : float, use_milliseconds : bool) -> String:
	var minutes = time / 60
	var seconds = fmod(time, 60)

	if not use_milliseconds:
		return "%02d:%02d" % [minutes, seconds]

	var milliseconds = fmod(time, 1) * 100
	
	match time:
		_ when time < GlobalVars.star_value[3]:
			GlobalVars.star_count = 3
			stars = "[color=#FFE470]★★★[/color]"
			return "[color=#FFE470]%02d:%02d:%02d[/color]" % [minutes, seconds, milliseconds]
		_ when time < GlobalVars.star_value[2]:
			GlobalVars.star_count = 2
			stars = "[color=#C4C4C4]★★[/color]"
			return "[color=#C4C4C4]%02d:%02d:%02d[/color]" % [minutes, seconds, milliseconds]
		_ when time < GlobalVars.star_value[1]:
			GlobalVars.star_count = 1
			stars = "[color=#CC8345]★[/color]"
			return "[color=#CC8345]%02d:%02d:%02d[/color]" % [minutes, seconds, milliseconds]
		_ :
			stars = ""
			GlobalVars.star_count = 0
			return "[color=#FFDEDE]%02d:%02d:%02d[/color]" % [minutes, seconds, milliseconds]


func _ready() -> void:
	self.show()
	GlobalSignals.connect("tutorial_6", show_self)
	
	if GlobalVars.tutorial_mode:
		self.hide()

func show_self():
	self.show()

func _on_ui_lvl_end() -> void:
	GlobalVars.timer_frozen = true
	await get_tree().create_timer(0.1).timeout
	if !GlobalVars.won:
		self.hide()
