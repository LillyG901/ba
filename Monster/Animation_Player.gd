extends CharacterBody2D

@onready var _animation_player = $AnimationPlayer
@onready var _animation_player2 = $AnimationPlayer2

func _ready() -> void:
	_animation_player.play("slime_wobblr")
	_animation_player2.play("sclera")
