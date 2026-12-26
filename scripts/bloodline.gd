class_name Bloodline
extends Node

signal generation_changed(new_character: Character)
signal energy_changed(new_energy: int)
signal age_changed(new_age: int)
signal event_logged(text: String)
signal bloodline_ended(last_character: Character)

const BABY_COST: int = 100
const OLD_AGE_PART: float = 0.75 # warn the player after this part of the lifespan

@export var regen_seconds: float = 5.0 # real seconds per 1 energy
@export var age_rate: float = 1.0 # years of age per real second

var current_character: Character = null
var all_characters: Array[Character] = []
var regen_timer: float = 0.0

func start_new_bloodline(first_name: String) -> void:
	var first_character := Character.new(first_name, 1, null)
	current_character = first_character
	all_characters.append(first_character)
	log_event("Started the bloodline")

func to_array() -> Array:
	var result := []
	for c in all_characters:
		var data := c.to_dict()
		data["parent"] = all_characters.find(c.parent)
		result.append(data)
	return result

func load_from_array(saved: Array) -> void:
	for data: Dictionary in saved:
		var c := Character.from_dict(data)
		var parent_index := int(data["parent"])
		if parent_index >= 0:
			c.parent = all_characters[parent_index]
			c.parent.children.append(c)
		all_characters.append(c)
	current_character = all_characters.back()

func create_offspring(p_name: String, picked_trait: String) -> Character:
	if not current_character.is_alive:
		return null
	if current_character.energy < BABY_COST:
		return null
	else:
		add_energy(-BABY_COST)
		var child := Character.new(p_name, current_character.generation + 1, current_character)
		var genes := Traits.inherit(current_character.traits, picked_trait)
		child.traits = genes["traits"]
		child.mutation = genes["mutation"]
		child.max_lifespan += Traits.bonus(child, "long_life")
		all_characters.append(child)
		current_character.children.append(child)
		return child

# Writes to the current character's life story
func log_event(text: String) -> void:
	current_character.major_events.append("Age %d: %s" % [int(current_character.age), text])
	event_logged.emit(text)

# Returns false if this character already found the place
func discover(place: String) -> bool:
	if not current_character.is_alive or place in current_character.discoveries:
		return false
	current_character.discoveries.append(place)
	log_event("Discovered %s" % place)
	return true

func add_energy(amount: int) -> void:
	if not current_character.is_alive:
		return
	current_character.energy += amount
	energy_changed.emit(current_character.energy)

func advance_generation(new_character: Character) -> void:
	log_event("Had a baby named %s" % new_character.character_name)
	current_character.die("Passed on the legacy")
	current_character = new_character
	regen_timer = 0.0
	generation_changed.emit(current_character)
	log_event("Born, child of %s" % new_character.parent.character_name)
	if new_character.mutation != "":
		log_event("Mutation! %s" % new_character.mutation)

func _process(delta: float) -> void:
	if current_character == null or not current_character.is_alive:
		return
	regen_timer += delta * (1.0 + Traits.bonus(current_character, "energy_saver"))
	if regen_timer >= regen_seconds:
		regen_timer -= regen_seconds
		add_energy(1)
	var old_year := int(current_character.age)
	current_character.age += delta * age_rate
	var new_year := int(current_character.age)
	if new_year != old_year:
		age_changed.emit(new_year)
		if new_year == int(current_character.max_lifespan * OLD_AGE_PART):
			log_event("Getting old. Time to think about a baby!")
	if current_character.age >= current_character.max_lifespan:
		_die_of_old_age()

func _die_of_old_age() -> void:
	var c := current_character
	assert(c.children.is_empty(), "v1: a character with children should already be dead")
	log_event("Died of old age")
	c.die("Old age")
	bloodline_ended.emit(c)
