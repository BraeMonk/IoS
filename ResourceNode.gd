extends Area2D

@export var resource_type: String = "wood"
@export var amount: int = 3
@export var respawn: bool = false
@export var respawn_time: float = 60.0

var _current_amount: int = 0


func _ready() -> void:
	add_to_group("resource")
	_current_amount = amount


func harvest() -> void:
	if _current_amount <= 0:
		return

	var inv: Node = get_node("/root/Inventory")
	inv.call("add_item", resource_type, 1)
	_current_amount -= 1

	if _current_amount <= 0:
		if respawn:
			hide()
			var t := Timer.new()
			t.wait_time = respawn_time
			t.one_shot = true
			add_child(t)
			t.timeout.connect(_on_respawn_timeout)
			t.start()
		else:
			queue_free()


func _on_respawn_timeout() -> void:
	_current_amount = amount
	show()
