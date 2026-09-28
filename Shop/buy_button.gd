extends TextureButton

# 0 -> available for purchase
# 1 -> able to be put on
# 2 -> able to be taken off
var state = 0
@export var price_tag: Label
@export var hat_text: Texture
@export var model: Sprite2D

func _pressed() -> void:
	match state:
		0: buy()
		1: put_on_hat()
		2: take_off_hat()
		_: print("error in shop")

signal noMoney 
func buy():
	var price = int(price_tag.text.split(" ")[2])
	if GlobalVars.curCoins >= price:
		GlobalVars.curCoins -= price
		get_tree().call_group("display_data", "update_data")
		bought()
		state = 1
	else:
		noMoney.emit()
		return

func take_off_hat():
	# change button texture
	var text_def = load("res://Assets/Hat_On_Button_def.png")
	var text_hov = load("res://Assets/Hat_On_Button_hov.png")
	var text_pres = load("res://Assets/Hat_On_Button_pres.png")
	self.texture_normal = text_def
	self.texture_hover = text_hov
	self.texture_pressed = text_pres
	# take off hat (showroom, general)
	model.texture = null
	GlobalVars.curHat.erase(hat_text)

	state = 1
	return

func put_on_hat():
	state = 2
	# change button texture
	var text_def = load("res://Assets/Hat_Off_Button_def.png")
	var text_hov = load("res://Assets/Hat_Off_Button_hov.png")
	var text_pres = load("res://Assets/Hat_Off_Button_pres.png")
	self.texture_normal = text_def
	self.texture_hover = text_hov
	self.texture_pressed = text_pres
	# put on hat (showroom, general)
	model.texture = hat_text
	if not hat_text in GlobalVars.curHat:
		GlobalVars.curHat.append(hat_text)
	return

func bought():
	var text_def = load("res://Assets/Hat_On_Button_def.png")
	var text_hov = load("res://Assets/Hat_On_Button_hov.png")
	var text_pres = load("res://Assets/Hat_On_Button_pres.png")
	self.texture_normal = text_def
	self.texture_hover = text_hov
	self.texture_pressed = text_pres
	price_tag.text = ""




func set_state_value(i):
	state = int(i)
	match state:
		0: return
		1: bought()
		2: 
			put_on_hat()
			price_tag.text = ""
		_: print("error in shop(set_state)")
