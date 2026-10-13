extends GridContainer
@export var box_scene: PackedScene
var letter_count = 0

func _ready() -> void:
	GlobalSignals.connect("level_start", start_notepad_generation)

func start_notepad_generation():
		# create alphabet labels
	format(GlobalVars.alphabet)
	self.columns = letter_count
	
	# create checkboxes
	create_checkboxes()

func create_checkboxes():
	for i in range(letter_count):
		if ( 0 < i and i < letter_count -1 ):
			var checkbox = box_scene.instantiate()
			add_child(checkbox)
		else: 
			var lbl = Label.new()
			add_child(lbl)


func format(formula: String):
	letter_count+= 1
	var empty_lbl1 = Label.new()
	add_child(empty_lbl1)
	var charray = formula.split("")
	charray.sort()
	for charac in charray:
		letter_count += 1
		var lbl = Label.new()
		lbl.text = " " + charac + " "
		lbl.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
		lbl.add_theme_color_override("font_color", Color("69583c"))
		add_child(lbl)
	letter_count+= 1
	var empty_lbl = Label.new()
	add_child(empty_lbl)

func _on_button_pressed() -> void:
	create_checkboxes()
