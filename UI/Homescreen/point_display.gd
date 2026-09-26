extends Label

func _ready() -> void:
	update_data()

func update_data() -> void:
	self.text = "Points: " + str(GlobalVars.pointTotal)
