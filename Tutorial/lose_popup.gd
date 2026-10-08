extends Panel

@export var textbox: PanelContainer
@export var highlight: Panel

func _ready() -> void:
	GlobalSignals.connect("level_has_ended", lose_pop_up)
	

func lose_pop_up():
	print("hello I get called")
	if !GlobalVars.won:
		get_tree().call_group("Mobs", "remove_highlight")
		highlight.hide()
		textbox.hide()
		self.show()
