extends Label

func _ready() -> void:
	update_data()
	GlobalSignals.connect("tutorial_6", tutorial)

func tutorial():
	self.text = "Tutorial"


func update_data() -> void:
	if !GlobalVars.campaign_mode:
		self.text = "Level: " + str(GlobalVars.curLevel)
	else:
			var cur_camp = GlobalVars.played_levels[len(GlobalVars.played_levels)-1]
			var camp_level = cur_camp[0]
			
			self.text = "Campaign" #+ str(camp_level)
