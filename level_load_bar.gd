extends ProgressBar

func set_up_params():
	self.max_value = DifLvL.reps

func _process(delta: float) -> void:
	value = DifLvL.it
