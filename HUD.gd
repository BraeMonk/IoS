extends CanvasLayer

@onready var root: Control = $Root
@onready var inventory_label: Label = $Root/InventoryLabel
@onready var message_label: Label = $Root/MessageLabel
@onready var island_label: Label = $Root/IslandLabel
@onready var map_panel: Control = $Root/MapPanel

var message_timer: float = 0.0


func _ready() -> void:
	var inv: Node = get_node("/root/Inventory")
	inv.inventory_changed.connect(_on_inventory_changed)
	_on_inventory_changed()

	map_panel.visible = false
	_update_island_label()


func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message_label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_map"):
		map_panel.visible = not map_panel.visible
		map_panel.queue_redraw()
		if map_panel.visible:
			show_message("Map opened (M to close).", 1.5)


func show_message(msg: String, duration: float = 2.0) -> void:
	message_label.text = msg
	message_timer = duration


func _on_inventory_changed() -> void:
	var inv: Node = get_node("/root/Inventory")
	var items: Dictionary = inv.call("get_items")

	var parts: Array[String] = []
	var keys: Array = items.keys()
	keys.sort()
	for k in keys:
		var key_str: String = str(k)
		var amt: int = int(items[key_str])
		parts.append(key_str.capitalize() + ": " + str(amt))

	if parts.size() == 0:
		inventory_label.text = "Inventory: (empty)"
	else:
		inventory_label.text = "Inventory: " + "  |  ".join(parts)


func _update_island_label() -> void:
	var gs: Node = get_node("/root/GameState")
	var seed: int = gs.current_seed
	var biome: String = gs.current_biome
	island_label.text = "Island " + str(seed) + " (" + biome + ")"
