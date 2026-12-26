extends CanvasLayer

signal create_requested(baby_name: String, picked_trait: String)
signal closed

@onready var name_edit: LineEdit = %NameEdit
@onready var trait_buttons: HBoxContainer = %TraitButtons
@onready var trait_info: Label = %TraitInfo
@onready var message_label: Label = %MessageLabel
@onready var create_button: Button = %CreateButton
@onready var close_button: Button = %CloseButton

var picked_trait: String = ""

func _ready() -> void:
	hide()
	close_button.pressed.connect(close)
	create_button.pressed.connect(_request_create)
	name_edit.text_submitted.connect(func(_text: String) -> void: _request_create())

func open(parent: Character) -> void:
	_build_trait_buttons(parent)
	name_edit.clear()
	show_message("")
	show()
	name_edit.grab_focus()

func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()

func _build_trait_buttons(parent: Character) -> void:
	picked_trait = ""
	trait_info.text = "Your baby inherits your traits. Pick one to boost."
	for old in trait_buttons.get_children():
		old.queue_free()
	var group := ButtonGroup.new()
	for id: String in Traits.DATA:
		var level := parent.get_trait(id)
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if level >= Traits.MAX_LEVEL:
			button.text = "%s\nMAX" % Traits.DATA[id]["name"]
		else:
			button.text = "%s\n%d > %d" % [Traits.DATA[id]["name"], level, level + 1]
		button.pressed.connect(_on_trait_picked.bind(id))
		trait_buttons.add_child(button)

func _on_trait_picked(id: String) -> void:
	picked_trait = id
	trait_info.text = Traits.DATA[id]["description"]
	show_message("")

func show_message(text: String) -> void:
	message_label.text = text

func _request_create() -> void:
	var baby_name := name_edit.text.strip_edges()
	if baby_name.is_empty():
		show_message("Give your baby a name first!")
		return
	if picked_trait == "":
		show_message("Pick a trait to boost!")
		return
	create_requested.emit(baby_name, picked_trait)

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
