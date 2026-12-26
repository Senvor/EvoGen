extends Node

# Autoload "SaveGame". Reads and writes the one save file, and tells main.tscn how to start.

const SAVE_PATH := "user://save.json"

var start_name: String = "Alex"
var continue_saved: bool = false

func has_save() -> bool:
	return not read().is_empty()

func write(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save the game")
		return
	file.store_string(JSON.stringify(data))

# Returns {} if there is no save or the file is broken
func read() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(SAVE_PATH)) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	if not data.has_all(["world_seed", "player_x", "player_y", "characters"]) or data["characters"].is_empty():
		return {}
	return data

func delete() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
