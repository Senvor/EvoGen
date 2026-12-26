class_name Bloodline
extends Node

signal generation_changed(new_character: Character)
signal energy_changed(new_energy: int)
signal age_changed(new_age: int)
signal bloodline_ended(last_character: Character)

const BABY_COST: int = 100

@export var regen_seconds: float = 5.0 # real seconds per 1 energy
@export var age_rate: float = 1.0 # years of age per real second

var current_character: Character = null
var all_characters: Array[Character] = []
var regen_timer: float = 0.0

func start_new_bloodline() -> void:
	var first_character := Character.new("Alex", 1, null)
	current_character = first_character
	all_characters.append(first_character)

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

func add_energy(amount: int) -> void:
	if not current_character.is_alive:
		return
	current_character.energy += amount
	energy_changed.emit(current_character.energy)

func advance_generation(new_character: Character) -> void:
	current_character.die("Replaced by offspring")
	current_character = new_character
	regen_timer = 0.0
	generation_changed.emit(current_character)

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
	if current_character.age >= current_character.max_lifespan:
		_die_of_old_age()

func _die_of_old_age() -> void:
	var c := current_character
	assert(c.children.is_empty(), "v1: a character with children should already be dead")
	c.die("old age")
	bloodline_ended.emit(c)
