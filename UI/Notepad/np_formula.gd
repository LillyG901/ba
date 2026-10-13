extends GridContainer
@export var box_scene: PackedScene
var clause_count = 0

func _ready() -> void:
	GlobalSignals.connect("level_start", start_notepad_generation)

func start_notepad_generation():
	# create alphabet labels
	var formula = SatSolver.convert_seed_to_formula(GlobalVars.lvl_seed, SatSolver.form_display)
	format(formula)
	self.columns = clause_count
	
	# create checkboxes
	create_checkboxes()


func create_checkboxes():
	for i in range(clause_count):
		if ( i%2 == 0 ):
			var checkbox = box_scene.instantiate()
			add_child(checkbox)
		else: 
			var lbl = Label.new()
			add_child(lbl)
	
	var add_row_button = get_node("Button")
	move_child(add_row_button, -1)


func format(formula: String):
	var charray = formula.split(" ∧ ")
	var i = 0
	for charac in charray:
		i += 1
		clause_count += 1
		var lbl = Label.new()
		lbl.text = charac
		lbl.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
		lbl.add_theme_color_override("font_color", Color("69583c"))
		add_child(lbl)
		
		if (i < charray.size()):
			clause_count += 1
			var and_lbl = Label.new()
			and_lbl.text = " ∧ "
			and_lbl.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
			and_lbl.add_theme_color_override("font_color", Color("69583c"))
			add_child(and_lbl)
		else:
			clause_count+= 1
			var empty_lbl = Label.new()
			add_child(empty_lbl)


func _on_button_pressed() -> void:
	create_checkboxes()
