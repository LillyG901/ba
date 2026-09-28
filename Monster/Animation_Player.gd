extends CharacterBody2D

@onready var _animation_player = $AnimationPlayer
@onready var _animation_player2 = $AnimationPlayer2
@onready var _animation_hat = $AnimationHat
@export var hat: Sprite2D
@export var dead_hat: Sprite2D

func _ready() -> void:
	_animation_player.play("slime_wobblr")
	_animation_player2.play("sclera")
	_animation_hat.play("hat")
	
	var i = randi()%len(GlobalVars.curHat)
	hat.texture = GlobalVars.curHat[i]
	dead_hat.texture = hat.texture
