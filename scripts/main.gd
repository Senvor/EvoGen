extends Node2D

@onready var bloodline: Node = $Bloodline
@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	bloodline.start_new_bloodline()
	player.character = bloodline.current_character
	hud.show_character(bloodline.current_character)
	bloodline.energy_changed.connect(hud.set_energy)
	bloodline.generation_changed.connect(on_generation_changed)

func on_generation_changed(new_character: Character) -> void:
	player.character = new_character
	print("Now playing: ", new_character.character_name)
	hud.show_character(new_character)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_new_generation"):
		print("G pressed")
		var child: Character = bloodline.create_offspring("Child")
		if child == null:
			return
		bloodline.advance_generation(child)
