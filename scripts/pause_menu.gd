extends CanvasLayer

signal closed
signal tree_requested
signal menu_requested

@onready var resume_button: Button = %ResumeButton
@onready var tree_button: Button = %TreeButton
@onready var menu_button: Button = %MenuButton

func _ready() -> void:
	hide()
	resume_button.pressed.connect(close)
	tree_button.pressed.connect(tree_requested.emit)
	menu_button.pressed.connect(menu_requested.emit)

func open() -> void:
	show()
	resume_button.grab_focus()

func close() -> void:
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
