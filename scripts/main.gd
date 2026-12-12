extends Node2D

@onready var bloodline: Node = $Bloodline
@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var camera: Camera2D = $Player/Camera2D
@onready var tile_map: TileMapLayer = $TileMapLayer

func _ready() -> void:
	generate_world()
	setup_camera_limits()
	bloodline.start_new_bloodline()
	player.character = bloodline.current_character
	hud.show_character(bloodline.current_character)
	bloodline.energy_changed.connect(hud.set_energy)
	bloodline.generation_changed.connect(on_generation_changed)
	bloodline.age_changed.connect(hud.set_age)
	bloodline.bloodline_ended.connect(on_bloodline_ended)
	print("limits: ", camera.limit_left, " ", camera.limit_top, " ", camera.limit_right, " ", camera.limit_bottom)

func on_generation_changed(new_character: Character) -> void:
	player.character = new_character
	print("Now playing: ", new_character.character_name, " lifespan: ", new_character.max_lifespan)
	hud.show_character(new_character)

func on_bloodline_ended(last_character: Character) -> void:
	print("GAME OVER: ", last_character.character_name, " died of ", last_character.death_cause, " at age ", int(last_character.age))
	player.set_physics_process(false)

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

# ---------------- World generator ----------------
# Builds a new 200x150 test world every run. Set world_seed to a number to get the same world again (0 = random).
@export var world_seed: int = 0

const MAP_W := 200
const MAP_H := 150
const MAP_ORIGIN := Vector2i(-1, -1)
const SPAWN_CELL := Vector2i(1, 6)

enum T { GRASS, FLOWERS, PATH, SAND, WOOD_FLOOR, STONE_FLOOR, CAVE_FLOOR, BRIDGE, WATER, TREE, ROCK, BRICK, WOOD_WALL, BORDER, CROPS, CAMPFIRE }
const ATLAS := [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
	Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3),
]
const SOLID := [T.WATER, T.TREE, T.ROCK, T.BRICK, T.WOOD_WALL, T.BORDER, T.CAMPFIRE]

var rng := RandomNumberGenerator.new()
var grid := PackedInt32Array()

func generate_world() -> void:
	if world_seed == 0:
		rng.randomize()
	else:
		rng.seed = world_seed
	print("World seed: ", rng.seed)
	grid.resize(MAP_W * MAP_H)
	grid.fill(T.GRASS)

	var forest_noise := _make_noise(0.05)
	var detail_noise := _make_noise(0.15)

	# Lake
	var lake := Vector2(rng.randi_range(100, 140), rng.randi_range(60, 80))
	var lake_r := Vector2(rng.randi_range(13, 20), rng.randi_range(9, 14))
	for y in MAP_H:
		for x in MAP_W:
			var d := pow((x - lake.x) / lake_r.x, 2) + pow((y - lake.y) / lake_r.y, 2) + detail_noise.get_noise_2d(x, y) * 0.25
			if d < 1.0:
				_put(x, y, T.WATER)
			elif d < 1.6:
				_put(x, y, T.SAND)

	# Mountains (south-east)
	for y in range(85, MAP_H):
		for x in range(120, MAP_W):
			var m := (x - 150) / 45.0 + (y - 95) / 45.0 + forest_noise.get_noise_2d(x + 300, y + 300) * 0.8
			if m > 0.55:
				_put(x, y, T.ROCK)

	# Forests and flowers
	for y in MAP_H:
		for x in MAP_W:
			if _cell_at(x, y) != T.GRASS:
				continue
			var f := (forest_noise.get_noise_2d(x, y) + 1.0) * 0.5
			var in_forest := (y < 45 and x > 40) or (x < 35 and y > 60)
			if in_forest and f > 0.48 and rng.randf() < 0.7:
				_put(x, y, T.TREE)
			elif f > 0.7 and rng.randf() < 0.35:
				_put(x, y, T.TREE)
			elif (detail_noise.get_noise_2d(x, y) + 1.0) * 0.5 > 0.72:
				_put(x, y, T.FLOWERS)

	# Desert (south-west)
	for y in range(110, MAP_H):
		for x in range(0, 70):
			if _cell_at(x, y) in [T.GRASS, T.FLOWERS, T.TREE] and forest_noise.get_noise_2d(x + 90, y + 90) > -0.4:
				_put(x, y, T.SAND)
	for i in 60:
		var p := Vector2i(rng.randi_range(2, 68), rng.randi_range(112, MAP_H - 3))
		if _cell_at(p.x, p.y) == T.SAND:
			_put(p.x, p.y, T.ROCK)

	# Rivers: one from the north edge into the lake, one from the lake to the east edge
	var north_x := rng.randi_range(80, 110)
	_river([Vector2(north_x, 0), Vector2(north_x + 3, 20), Vector2(lerp(float(north_x), lake.x, 0.6), 40), lake], 2)
	_river([lake, Vector2(lake.x + 25, lake.y - rng.randi_range(-6, 6)), Vector2(182, rng.randi_range(60, 80)), Vector2(MAP_W - 1, rng.randi_range(60, 80))], 2)

	var poi := {}

	# Starting village around spawn
	var s := SPAWN_CELL - MAP_ORIGIN
	_clear(0, 0, 38, 30, T.GRASS)
	_hut(6, 2, 7, 6, "s"); _hut(16, 2, 8, 6, "s"); _hut(27, 3, 7, 7, "w")
	_hut(6, 16, 8, 7, "n"); _hut(18, 18, 6, 6, "n")
	_clear(27, 14, 9, 13, T.CROPS)
	for y in range(14, 27):
		_put(26, y, T.PATH)
	for x in 37:
		_put(x, 11, T.PATH); _put(x, 12, T.PATH)
	_put(14, 13, T.CAMPFIRE)
	poi["village"] = Vector2i(20, 11)

	# Ruins
	var r := Vector2i(rng.randi_range(45, 60), rng.randi_range(18, 30))
	_clear(r.x - 2, r.y - 2, 22, 16, T.GRASS)
	for x in range(r.x, r.x + 18):
		if rng.randf() < 0.75: _put(x, r.y, T.BRICK)
		if rng.randf() < 0.75: _put(x, r.y + 11, T.BRICK)
	for y in range(r.y, r.y + 12):
		if rng.randf() < 0.75: _put(r.x, y, T.BRICK)
		if rng.randf() < 0.75: _put(r.x + 17, y, T.BRICK)
	for y in range(r.y + 1, r.y + 11):
		for x in range(r.x + 1, r.x + 17):
			_put(x, y, T.STONE_FLOOR if rng.randf() < 0.8 else T.GRASS)
	for i in 10:
		_put(rng.randi_range(r.x + 2, r.x + 15), rng.randi_range(r.y + 2, r.y + 9), T.BRICK)
	_clear(r.x + 8, r.y + 10, 2, 2, T.STONE_FLOOR)
	poi["ruins"] = Vector2i(r.x + 9, r.y + 13)

	# Keep
	var k := Vector2i(rng.randi_range(145, 165), rng.randi_range(8, 16))
	_clear(k.x - 3, k.y - 3, 34, 30, T.GRASS)
	for y in range(k.y, k.y + 24):
		for x in range(k.x, k.x + 28):
			var edge := x in [k.x, k.x + 1, k.x + 26, k.x + 27] or y in [k.y, k.y + 1, k.y + 22, k.y + 23]
			_put(x, y, T.BRICK if edge else T.STONE_FLOOR)
	_clear(k.x + 12, k.y + 22, 4, 2, T.STONE_FLOOR)
	_hut(k.x + 8, k.y + 5, 12, 8, "s", T.BRICK, T.WOOD_FLOOR)
	poi["keep"] = Vector2i(k.x + 14, k.y + 26)

	# Fishing village on the lake's west shore
	var fx := int(lake.x - lake_r.x) - 30
	var fy := int(lake.y) + 6
	for h in [Vector2i(fx + 2, fy), Vector2i(fx + 10, fy + 6), Vector2i(fx, fy + 10)]:
		_clear(h.x - 1, h.y - 1, 9, 8, T.GRASS)
		_hut(h.x, h.y, 7, 6, "n")
	for x in range(fx + 18, int(lake.x - lake_r.x) + 4):
		_put(x, int(lake.y), T.BRIDGE); _put(x, int(lake.y) + 1, T.BRIDGE)
	poi["fishing"] = Vector2i(fx + 8, fy - 2)

	# Caves carved into the mountains
	for i in 4:
		_carve(Vector2i(rng.randi_range(130, 180), rng.randi_range(95, 140)), 180)
	var chambers := [Vector2i(160, 115), Vector2i(178, 135), Vector2i(145, 130)]
	for c in chambers:
		for y in range(c.y - 4, c.y + 5):
			for x in range(c.x - 6, c.x + 7):
				if pow(x - c.x, 2) / 36.0 + pow(y - c.y, 2) / 16.0 < 1.0:
					_put(x, y, T.CAVE_FLOOR)
	poi["cave"] = Vector2i(128, 96)
	_road(poi["cave"], chambers[2], 1, T.CAVE_FLOOR)

	# Desert camp with an oasis
	var d := Vector2i(rng.randi_range(20, 45), rng.randi_range(120, 132))
	_clear(d.x - 2, d.y, 16, 10, T.SAND)
	_clear(d.x, d.y + 3, 4, 4, T.WATER)
	for c in [Vector2i(8, 2), Vector2i(10, 6), Vector2i(6, 8)]:
		_put(d.x + c.x, d.y + c.y, T.CAMPFIRE)
	poi["desert"] = Vector2i(d.x + 6, d.y - 1)

	# Forest campsite
	var fc := Vector2i(rng.randi_range(8, 22), rng.randi_range(70, 95))
	_clear(fc.x - 5, fc.y - 4, 12, 10, T.GRASS)
	_put(fc.x, fc.y, T.CAMPFIRE)
	poi["forest_camp"] = Vector2i(fc.x, fc.y - 5)

	# Standing stones
	var st := Vector2i(rng.randi_range(65, 85), rng.randi_range(45, 60))
	for a in 8:
		_put(int(st.x + 9 * cos(a * PI / 4)), int(st.y + 9 * sin(a * PI / 4)), T.ROCK)
	poi["stones"] = st + Vector2i(0, 9)

	# Roads from a central hub to every place
	var hub := Vector2i(60, 60)
	_clear(hub.x - 3, hub.y - 3, 7, 7, T.PATH)
	for key in poi:
		_road(hub, poi[key], 1, T.PATH)
	_road(poi["keep"], Vector2i(k.x + 14, k.y + 23), 1, T.STONE_FLOOR)

	# Keep spawn clear
	for y in range(s.y - 1, s.y + 4):
		for x in range(s.x - 1, s.x + 3):
			if _cell_at(x, y) in SOLID:
				_put(x, y, T.GRASS)

	# Border
	for x in MAP_W:
		_put(x, 0, T.BORDER); _put(x, MAP_H - 1, T.BORDER)
	for y in MAP_H:
		_put(0, y, T.BORDER); _put(MAP_W - 1, y, T.BORDER)

	# Write to the TileMapLayer
	tile_map.clear()
	for y in MAP_H:
		for x in MAP_W:
			tile_map.set_cell(MAP_ORIGIN + Vector2i(x, y), 0, ATLAS[grid[y * MAP_W + x]])

func _make_noise(freq: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = rng.randi()
	n.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	n.frequency = freq
	n.fractal_octaves = 2
	return n

func _in(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < MAP_W and y < MAP_H

func _cell_at(x: int, y: int) -> int:
	return grid[y * MAP_W + x] if _in(x, y) else T.BORDER

func _put(x: int, y: int, t: int) -> void:
	if _in(x, y):
		grid[y * MAP_W + x] = t

func _clear(x0: int, y0: int, w: int, h: int, t: int) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			_put(x, y, t)

func _hut(x0: int, y0: int, w: int, h: int, door: String, wall: int = T.WOOD_WALL, floor_t: int = T.WOOD_FLOOR) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			var edge := x == x0 or x == x0 + w - 1 or y == y0 or y == y0 + h - 1
			_put(x, y, wall if edge else floor_t)
	var mx := x0 + w / 2
	var my := y0 + h / 2
	match door: # doors are 2 cells wide so the player fits
		"s": _put(mx, y0 + h - 1, floor_t); _put(mx - 1, y0 + h - 1, floor_t)
		"n": _put(mx, y0, floor_t); _put(mx - 1, y0, floor_t)
		"e": _put(x0 + w - 1, my, floor_t); _put(x0 + w - 1, my - 1, floor_t)
		"w": _put(x0, my, floor_t); _put(x0, my - 1, floor_t)

func _river(points: Array, width: int) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var steps := int(max(abs(b.x - a.x), abs(b.y - a.y))) * 2 + 1
		for j in steps + 1:
			var p := a.lerp(b, float(j) / steps)
			for dy in range(-width, width + 1):
				for dx in range(-width, width + 1):
					if dx * dx + dy * dy <= width * width:
						_put(int(p.x) + dx, int(p.y) + dy, T.WATER)

func _road(from: Vector2i, to: Vector2i, width: int, tile: int) -> void:
	var p := from
	while p != to:
		if p.x != to.x and (p.y == to.y or rng.randf() < 0.6):
			p.x += 1 if to.x > p.x else -1
		else:
			p.y += 1 if to.y > p.y else -1
		for dy in range(-width, width + 1):
			for dx in range(-width, width + 1):
				var t := _cell_at(p.x + dx, p.y + dy)
				if t == T.WATER:
					_put(p.x + dx, p.y + dy, T.BRIDGE)
				elif t in [T.TREE, T.ROCK, T.GRASS, T.FLOWERS, T.SAND]:
					_put(p.x + dx, p.y + dy, tile)

func _carve(start: Vector2i, steps: int) -> void:
	var p := start
	for i in steps:
		for dy in range(-1, 3):
			for dx in range(-1, 2):
				var q := p + Vector2i(dx, dy)
				if q.x > 0 and q.y > 0 and q.x < MAP_W - 1 and q.y < MAP_H - 1:
					_put(q.x, q.y, T.CAVE_FLOOR)
		p.x = clampi(p.x + [-1, 0, 1, 1][rng.randi() % 4], 122, MAP_W - 4)
		p.y = clampi(p.y + [-1, 0, 1, 1][rng.randi() % 4], 88, MAP_H - 5)
