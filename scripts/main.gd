extends Node2D

@onready var bloodline: Bloodline = $Bloodline
@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var camera: Camera2D = $Player/Camera2D
@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var biotech_site: Area2D = $BioTechSite
@onready var biotech_menu: CanvasLayer = $BioTechMenu
@onready var transition: CanvasLayer = $Transition
@onready var game_over: CanvasLayer = $GameOver
@onready var family_tree: CanvasLayer = $FamilyTree
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var autosave_timer: Timer = $AutosaveTimer
@onready var orb_spawner: Node2D = $OrbSpawner

const DISCOVER_DISTANCE: float = 330.0

func _ready() -> void:
	var saved: Dictionary = SaveGame.read() if SaveGame.continue_saved else {}
	if not saved.is_empty():
		tile_map.world_seed = int(saved["world_seed"])
	tile_map.generate_world()
	setup_camera_limits()
	orb_spawner.spawn_orbs(tile_map.get_reachable_spots())
	if saved.is_empty():
		bloodline.start_new_bloodline(SaveGame.start_name)
	else:
		bloodline.load_from_array(saved["characters"])
		player.position = Vector2(saved["player_x"], saved["player_y"])
		camera.reset_smoothing()
	player.character = bloodline.current_character
	hud.show_character(bloodline.current_character)
	bloodline.energy_changed.connect(hud.set_energy)
	bloodline.generation_changed.connect(on_generation_changed)
	bloodline.age_changed.connect(hud.set_age)
	bloodline.event_logged.connect(hud.show_toast)
	bloodline.bloodline_ended.connect(on_bloodline_ended)
	orb_spawner.orb_collected.connect(bloodline.add_energy)
	biotech_site.interacted.connect(on_biotech_interacted)
	biotech_menu.create_requested.connect(on_create_requested)
	biotech_menu.closed.connect(on_biotech_menu_closed)
	game_over.restart_requested.connect(on_restart_requested)
	game_over.tree_requested.connect(open_family_tree)
	game_over.menu_requested.connect(go_to_menu)
	pause_menu.closed.connect(on_pause_menu_closed)
	pause_menu.tree_requested.connect(open_family_tree)
	pause_menu.menu_requested.connect(go_to_menu)
	autosave_timer.timeout.connect(save_game)
	family_tree.closed.connect(on_family_tree_closed)
	transition.play("You are %s" % bloodline.current_character.character_name)
	save_game()

func _physics_process(_delta: float) -> void:
	hud.set_site_offset(biotech_site.position - player.position)
	for place: String in tile_map.places:
		if player.position.distance_to(tile_map.places[place]) < DISCOVER_DISTANCE:
			bloodline.discover(place)

func on_generation_changed(new_character: Character) -> void:
	player.character = new_character
	hud.show_character(new_character)
	transition.play("You are now %s\nGeneration %d" % [new_character.character_name, new_character.generation])

func on_bloodline_ended(last_character: Character) -> void:
	SaveGame.delete()
	biotech_menu.close()
	biotech_site.disable()
	player.can_move = false # after close(), which turns movement back on
	game_over.open(last_character, bloodline.all_characters.size())

func _unhandled_input(event: InputEvent) -> void:
	if biotech_menu.visible or game_over.visible:
		return
	if event.is_action_pressed("family_tree"):
		open_family_tree()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().paused = true
		pause_menu.open()

func on_pause_menu_closed() -> void:
	get_tree().paused = false

func open_family_tree() -> void:
	get_tree().paused = true
	family_tree.open(bloodline.all_characters)

func on_family_tree_closed() -> void:
	# Still paused if the tree was opened from the pause menu
	get_tree().paused = pause_menu.visible

func on_restart_requested() -> void:
	SaveGame.continue_saved = false
	get_tree().reload_current_scene()

func save_game() -> void:
	if not bloodline.current_character.is_alive:
		return
	SaveGame.write({
		"world_seed": tile_map.world_seed,
		"player_x": player.position.x,
		"player_y": player.position.y,
		"characters": bloodline.to_array(),
	})

func go_to_menu() -> void:
	save_game()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		save_game()

func on_biotech_interacted() -> void:
	if biotech_menu.visible:
		return
	player.can_move = false
	biotech_menu.open(bloodline.current_character)

func on_create_requested(baby_name: String, picked_trait: String) -> void:
	var child: Character = bloodline.create_offspring(baby_name, picked_trait)
	if child == null:
		biotech_menu.show_message("Not enough Energy!")
		return
	biotech_menu.close()
	bloodline.advance_generation(child)
	save_game()

func on_biotech_menu_closed() -> void:
	player.can_move = true

func setup_camera_limits() -> void:
	var used: Rect2i = tile_map.get_used_rect()
	var tile_size := Vector2(tile_map.tile_set.tile_size)
	var top_left: Vector2 = tile_map.to_global(Vector2(used.position) * tile_size)
	var bottom_right: Vector2 = tile_map.to_global(Vector2(used.end) * tile_size)
	camera.limit_left = int(top_left.x)
	camera.limit_top = int(top_left.y)
	camera.limit_right = int(bottom_right.x)
	camera.limit_bottom = int(bottom_right.y)
