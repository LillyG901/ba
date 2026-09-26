extends Button

func _pressed() -> void:
	SaveLoad.save()
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()
