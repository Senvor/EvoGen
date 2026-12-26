extends Node2D

@onready var bloodline: Node = $Bloodline
@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var camera: Camera2D = $Player/Camera2D
@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var biotech_site: Area2D = $BioTechSite
@onready var biotech_menu: CanvasLayer = $BioTechMenu

func _ready() -> void:
	tile_map.generate_world()
	setup_camera_limits()
	bloodline.start_new_bloodline()
	player.character = bloodline.current_character
	hud.show_character(bloodline.current_character)
	bloodline.energy_changed.connect(hud.set_energy)
	bloodline.generation_changed.connect(on_generation_changed)
	bloodline.age_changed.connect(hud.set_age)
	bloodline.bloodline_ended.connect(on_bloodline_ended)
	biotech_site.interacted.connect(on_biotech_interacted)
	biotech_menu.create_requested.connect(on_create_requested)
	biotech_menu.closed.connect(on_biotech_menu_closed)

func on_generation_changed(new_character: Character) -> void:
	player.character = new_character
	print("Now playing: ", new_character.character_name, " lifespan: ", new_character.max_lifespan)
	hud.show_character(new_character)

func on_bloodline_ended(last_character: Character) -> void:
	print("GAME OVER: ", last_character.character_name, " died of ", last_character.death_cause, " at age ", int(last_character.age))
	biotech_menu.close()
	biotech_site.disable()
	player.can_move = false # after close(), which turns movement back on

func on_biotech_interacted() -> void:
	player.can_move = false
	biotech_menu.open()

func on_create_requested(baby_name: String) -> void:
	var child: Character = bloodline.create_offspring(baby_name)
	if child == null:
		biotech_menu.show_message("Not enough Energy!")
		return
	biotech_menu.close()
	bloodline.advance_generation(child)

func on_biotech_menu_closed() -> void:
	player.can_move = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_new_generation"):
		print("G pressed")
		var child: Character = bloodline.create_offspring("Child")
		if child == null:
			return
		bloodline.advance_generation(child)

func setup_camera_limits() -> void:
	var used: Rect2i = tile_map.get_used_rect()
	var tile_size := Vector2(tile_map.tile_set.tile_size)
	var top_left: Vector2 = tile_map.to_global(Vector2(used.position) * tile_size)
	var bottom_right: Vector2 = tile_map.to_global(Vector2(used.end) * tile_size)
	camera.limit_left = int(top_left.x)
	camera.limit_top = int(top_left.y)
	camera.limit_right = int(bottom_right.x)
	camera.limit_bottom = int(bottom_right.y)
