class_name Character
extends Resource

const MIN_LIFESPAN: float = 60.00
const MAX_LIFESPAN: float = 90.00

@export var character_name: String = ""
@export var generation: int = 1
@export var is_alive: bool = true
@export var death_cause: String = ""
@export var age: float = 0.0
@export var max_lifespan: float = 0.0
@export var energy: int = 0
@export var traits: Dictionary = {}
@export var mutation: String = ""
@export var major_events: Array[String] = []
@export var discoveries: Array[String] = []

var parent: Character = null
var children: Array[Character] = []

func _init(p_name: String = "", p_generation: int = 1, p_parent: Character = null) -> void:
	character_name = p_name
	generation = p_generation
	parent = p_parent
	max_lifespan = randf_range(MIN_LIFESPAN, MAX_LIFESPAN)

func get_trait(id: String) -> int:
	return traits.get(id, 0)

func die(cause: String = "") -> void:
	is_alive = false
	death_cause = cause
