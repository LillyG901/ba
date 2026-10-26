extends ProgressBar


func set_up_params():
	self.max_value = DifLvL.reps

func _process(delta: float) -> void:
	if self.visible:	
		set_up_params()
		value = DifLvL.it
