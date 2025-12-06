extends Node

signal inventory_changed

var items: Dictionary = {}  # { String: int }


func add_item(t: String, amt: int = 1) -> void:
	var key: String = str(t)
	var current: int = items.get(key, 0)
	items[key] = current + amt
	inventory_changed.emit()


func remove_item(t: String, amt: int = 1) -> void:
	var key: String = str(t)
	if not items.has(key):
		return

	var current: int = items[key]
	current -= amt
	if current <= 0:
		items.erase(key)
	else:
		items[key] = current

	inventory_changed.emit()


func get_items() -> Dictionary:
	return items


func get_amount(t: String) -> int:
	var key: String = str(t)
	return items.get(key, 0)


func has_items(cost: Dictionary) -> bool:
	# cost = {"wood": 20, "fiber": 10} etc.
	for k in cost.keys():
		var key: String = str(k)
		var need: int = int(cost[k])
		var have: int = get_amount(key)
		if have < need:
			return false
	return true


func consume_items(cost: Dictionary) -> void:
	for k in cost.keys():
		var key: String = str(k)
		var amt: int = int(cost[k])
		remove_item(key, amt)
