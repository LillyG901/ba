extends Node2D
@export var mob_scene: PackedScene

func _ready() -> void:
	if GlobalVars.tutorial_mode:
		spawn()
	GlobalSignals.connect("finished_lvl_generation", spawn)
	GlobalVars.gen_monster_string()

func spawn():
	print("the signal goes through")
	spawn_monster(GlobalVars.monCount)


func spawn_monster(count: int):
	var x = 0
	var y = 0
	for i in range(count):
		x += 150
		if i%5 == 0:
			x = 5 
		if i%2 == 1:
			y = 230 + randi()%150
		else:
			y = randi()%100
		var mob = mob_scene.instantiate()
		mob.position = Vector2(x,y)
		mob.add_to_group("Mobs")
		add_child(mob)
	
