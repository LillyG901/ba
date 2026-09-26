extends Control

signal ui_lvl_end

func _on_wand_lvl_end() -> void:
	ui_lvl_end.emit()
