extends CanvasLayer

signal restart_requested
signal tree_requested
signal menu_requested

@onready var story_label: Label = %StoryLabel
@onready var restart_button: Button = %RestartButton
@onready var tree_button: Button = %TreeButton
@onready var menu_button: Button = %MenuButton

func _ready() -> void:
	hide()
	restart_button.pressed.connect(restart_requested.emit)
	tree_button.pressed.connect(tree_requested.emit)
	menu_button.pressed.connect(menu_requested.emit)

func open(last_character: Character, generations: int) -> void:
	story_label.text = "%s lived to age %d and had no baby to carry on.\nYour bloodline lasted %d %s." % [
		last_character.character_name, int(last_character.age),
		generations, "generation" if generations == 1 else "generations"]
	show()
	restart_button.grab_focus()
