extends Node

var selected_mode: String = "WILDERNESS"
const SAVE_PATH := "user://last_survivor_save.json"

func save_player(player: Node3D) -> bool:
	var data := {
		"mode": selected_mode,
		"position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"health": player.get("current_health"),
		"stamina": player.get("stamina"),
		"hunger": player.get("hunger"),
		"thirst": player.get("thirst"),
		"inventory": player.get("inventory")
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	return true

func load_player() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}
