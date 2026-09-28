extends Label


func _on_no_money() -> void:
	self.position = Vector2(208,208)
	self.show()
	var opacity = 1
	for i in range(50):
		self.position.y -= 2
		opacity -= 0.02
		self.add_theme_color_override("font_color", Color(0.412, 0.345, 0.235, opacity))
		await get_tree().create_timer(0.01).timeout
