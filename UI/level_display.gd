extends Label

func _ready() -> void:
	update_data()
	

func update_data() -> void:
	self.text = "Level: " + str(GlobalVars.curLevel)
