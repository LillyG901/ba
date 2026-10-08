extends TextureButton

@export var textbox: PanelContainer
@export var highlight: Panel

func _pressed() -> void:
	get_tree().call_group("Mobs", "remove_highlight")
	highlight.hide()
	textbox.hide()
