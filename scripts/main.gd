extends Node2D

@onready var bloodline: Node = $Bloodline
@onready var player: Player = $Player

func _ready() -> void:
	bloodline.start_new_bloodline()
	player.character = bloodline.current_character
	bloodline.generation_changed.connect(on_generation_changed)

func on_generation_changed(new_character: Character) -> void:
	player.character = new_character
	print("Now playing: ", new_character.character_name)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_new_generation"):
		print("G pressed")
		var child: Character = bloodline.create_offspring("Child")
		if child == null:
			return
		bloodline.advance_generation(child)
