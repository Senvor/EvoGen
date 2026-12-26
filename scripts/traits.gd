class_name Traits

# Every trait in the game. To add one: put it here, then use its "per_level" value where it matters.
const MAX_LEVEL: int = 5
const MUTATION_CHANCE: float = 0.2

const DATA: Dictionary = {
	"speed": {"name": "Speed", "description": "Walk 12% faster per level", "per_level": 0.12},
	"long_life": {"name": "Long life", "description": "Live 8 years longer per level", "per_level": 8.0},
	"energy_saver": {"name": "Energy saver", "description": "Regain energy 40% faster per level", "per_level": 0.4},
}

static func bonus(character: Character, id: String) -> float:
	return character.get_trait(id) * DATA[id]["per_level"]

# Parent's traits + the one you picked + a chance of mutation.
# Returns the new traits and a mutation text ("" if nothing mutated).
static func inherit(parent_traits: Dictionary, picked: String) -> Dictionary:
	var result: Dictionary = parent_traits.duplicate()
	if DATA.has(picked):
		result[picked] = mini(result.get(picked, 0) + 1, MAX_LEVEL)
	var mutation := ""
	if randf() < MUTATION_CHANCE:
		var id: String = DATA.keys().pick_random()
		var level: int = result.get(id, 0)
		var change: int = 1 if randf() < 0.7 else -1
		if level == 0:
			change = 1
		elif level == MAX_LEVEL:
			change = -1
		result[id] = level + change
		mutation = "%s went %s" % [DATA[id]["name"], "up" if change > 0 else "down"]
	return {"traits": result, "mutation": mutation}

static func describe(traits: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id: String in DATA:
		if traits.get(id, 0) > 0:
			parts.append("%s %d" % [DATA[id]["name"], traits[id]])
	return ", ".join(parts) if not parts.is_empty() else "No traits yet"
