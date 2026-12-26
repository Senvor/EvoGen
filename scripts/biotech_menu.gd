extends CanvasLayer

signal closed

@onready var name_edit: LineEdit = %NameEdit
@onready var close_button: Button = %CloseButton

func _ready() -> void:
	hide()
	close_button.pressed.connect(close)

func open() -> void:
	name_edit.clear()
	show()
	name_edit.grab_focus()

func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()

# _input runs before the name box sees the key
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_echo() and event.is_action("interact"):
		# Still holding the E that opened the menu: don't type "eeee"
		get_viewport().set_input_as_handled()
