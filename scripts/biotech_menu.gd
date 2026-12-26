extends CanvasLayer

signal create_requested(baby_name: String)
signal closed

@onready var name_edit: LineEdit = %NameEdit
@onready var message_label: Label = %MessageLabel
@onready var create_button: Button = %CreateButton
@onready var close_button: Button = %CloseButton

func _ready() -> void:
	hide()
	close_button.pressed.connect(close)
	create_button.pressed.connect(_request_create)
	name_edit.text_submitted.connect(func(_text: String) -> void: _request_create())

func open() -> void:
	name_edit.clear()
	show_message("")
	show()
	name_edit.grab_focus()

func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()

func show_message(text: String) -> void:
	message_label.text = text

func _request_create() -> void:
	var baby_name := name_edit.text.strip_edges()
	if baby_name.is_empty():
		show_message("Give your baby a name first!")
		return
	create_requested.emit(baby_name)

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
