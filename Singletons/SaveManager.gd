extends Node

const SAVE_PATH := "user://savegame.json"

func save_game() -> void:
	# Look up singletons safely at runtime
	var gs = get_node_or_null("/root/GameState")
	var inv = get_node_or_null("/root/Inventory")

	if gs == null or inv == null:
		# Autoloads not ready or project misconfigured
		return

	var data: Dictionary = {
		"game_state": gs.to_dict(),
		"inventory": inv.get_items()
	}

	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()


func load_game() -> void:
	var gs = get_node_or_null("/root/GameState")
	var inv = get_node_or_null("/root/Inventory")

	if gs == null or inv == null:
		# Can't load if singletons don't exist yet
		return

	if not FileAccess.file_exists(SAVE_PATH):
		gs.reset_defaults()
		return

	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		gs.reset_defaults()
		return

	var txt := f.get_as_text()
	f.close()

	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		gs.reset_defaults()
		return

	var d: Dictionary = parsed

	if d.has("game_state"):
		gs.from_dict(d["game_state"])
	else:
		gs.reset_defaults()

	if d.has("inventory"):
		inv.items = d["inventory"]
		inv.inventory_changed.emit()
