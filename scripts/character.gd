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

# Everything except parent/children, which Bloodline links back by index
func to_dict() -> Dictionary:
	return {
		"name": character_name, "generation": generation, "is_alive": is_alive,
		"death_cause": death_cause, "age": age, "max_lifespan": max_lifespan,
		"energy": energy, "traits": traits, "mutation": mutation,
		"major_events": major_events, "discoveries": discoveries,
	}

static func from_dict(data: Dictionary) -> Character:
	var c := Character.new(data["name"], int(data["generation"]))
	c.is_alive = data["is_alive"]
	c.death_cause = data["death_cause"]
	c.age = data["age"]
	c.max_lifespan = data["max_lifespan"]
	c.energy = int(data["energy"])
	for id: String in data["traits"]: # JSON turns ints into floats
		c.traits[id] = int(data["traits"][id])
	c.mutation = data["mutation"]
	c.major_events.assign(data["major_events"])
	c.discoveries.assign(data["discoveries"])
	return c

func get_trait(id: String) -> int:
	return traits.get(id, 0)

func die(cause: String = "") -> void:
	is_alive = false
	death_cause = cause
