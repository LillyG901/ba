extends ProgressBar

func _ready() -> void:
	self.min_value = GlobalVars.last_lvl_points
	self.max_value = GlobalVars.points_for_lvl_up

func _process(_delta: float) -> void:
	self.value = GlobalVars.pointTotal
