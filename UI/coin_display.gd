extends Label

func _ready() -> void:
	update_data()

func update_data() -> void:
	self.text = str(GlobalVars.curCoins) + " ⍟"
