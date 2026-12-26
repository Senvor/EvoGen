extends CanvasLayer

@onready var name_edit: LineEdit = %NameEdit
@onready var new_button: Button = %NewButton
@onready var continue_button: Button = %ContinueButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	new_button.pressed.connect(_start_new)
	name_edit.text_submitted.connect(func(_text: String) -> void: _start_new())
	continue_button.pressed.connect(_continue)
	quit_button.pressed.connect(get_tree().quit)
	quit_button.visible = not OS.has_feature("web")
	continue_button.visible = SaveGame.has_save()
	if continue_button.visible:
		new_button.text = "New bloodline (replaces your save)"
		continue_button.grab_focus()
	else:
		name_edit.grab_focus()

func _start_new() -> void:
	var typed := name_edit.text.strip_edges()
	SaveGame.start_name = typed if typed != "" else "Alex"
	SaveGame.continue_saved = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _continue() -> void:
	SaveGame.continue_saved = true
	get_tree().change_scene_to_file("res://scenes/main.tscn")
