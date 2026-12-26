extends CanvasLayer

signal closed

@onready var list: VBoxContainer = %List
@onready var close_button: Button = %CloseButton
@onready var scroll: ScrollContainer = %Scroll

func _ready() -> void:
	hide()
	close_button.pressed.connect(close)

func open(characters: Array[Character]) -> void:
	for old in list.get_children():
		old.queue_free()
	# Newest generation on top
	for i in range(characters.size() - 1, -1, -1):
		list.add_child(_make_card(characters[i]))
		if i > 0:
			list.add_child(_make_label("|", Color(1, 1, 1, 0.5), true))
	scroll.scroll_vertical = 0
	show()
	close_button.grab_focus()

func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("family_tree")):
		get_viewport().set_input_as_handled()
		close()

func _make_card(c: Character) -> PanelContainer:
	var card := PanelContainer.new()
	var margin := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	var box := VBoxContainer.new()
	card.add_child(margin)
	margin.add_child(box)
	var status := "alive, age %d" % int(c.age)
	if not c.is_alive:
		status = "%s at age %d" % [c.death_cause.to_lower(), int(c.age)]
	box.add_child(_make_label("Gen %d   %s   (%s)" % [c.generation, c.character_name, status], Color(1, 0.83, 0.3)))
	box.add_child(_make_label("Traits: " + Traits.describe(c.traits), Color(0.5, 0.95, 0.85)))
	for event in c.major_events:
		box.add_child(_make_label("- " + event, Color(0.85, 0.88, 0.9)))
	return card

func _make_label(text: String, color: Color, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
