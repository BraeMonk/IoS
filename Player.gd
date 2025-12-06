extends CharacterBody2D

@export var speed: float = 150.0

@onready var ia: Area2D = $InteractArea
@onready var GameState: Node = get_node("/root/GameState")

var target: Area2D = null

const RAFT_COST := {
	"wood": 20,
	"fiber": 10
}


func _ready() -> void:
	ia.area_entered.connect(_on_enter)
	ia.area_exited.connect(_on_exit)


func _physics_process(delta: float) -> void:
	var v: Vector2 = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	if v.length() > 0.0:
		v = v.normalized() * speed
	velocity = v
	move_and_slide()


func _input(e: InputEvent) -> void:
	if e.is_action_pressed("interact"):
		_interact()
	elif e.is_action_pressed("craft_raft"):
		_try_craft_raft()


func _on_enter(a: Area2D) -> void:
	if a.is_in_group("resource") or a.is_in_group("home_dock") or a.is_in_group("poi"):
		target = a
		var hud := _get_hud()
		if hud != null:
			if a.is_in_group("resource"):
				hud.call("show_message", "Press E to harvest.", 1.5)
			elif a.is_in_group("home_dock"):
				hud.call("show_message", "Press E to use the dock.", 1.5)
			elif a.is_in_group("poi"):
				hud.call("show_message", "Press E to investigate.", 1.5)


func _on_exit(a: Area2D) -> void:
	if a == target:
		target = null


func _interact() -> void:
	if target != null:
		if target.is_in_group("resource") and target.has_method("harvest"):
			target.harvest()
			return

		if target.is_in_group("home_dock"):
			# Travel via dock is blocked until raft is built
			if not GameState.raft_unlocked:
				var hud0 := _get_hud()
				if hud0 != null:
					hud0.call("show_message", "You need to build a raft (press R).", 2.5)
				return

			var main_dock: Node = get_tree().root.get_node("Main")
			if GameState.at_home and main_dock != null and main_dock.has_method("travel_back_from_home"):
				main_dock.travel_back_from_home()
				return
			elif not GameState.at_home and main_dock != null and main_dock.has_method("travel_to_home_island"):
				main_dock.travel_to_home_island()
				return

		if target.is_in_group("poi"):
			if target.has_variable("poi_type"):
				print("Interacted with POI of type: ", target.poi_type)
			else:
				print("Interacted with POI.")
			var hud1 := _get_hud()
			if hud1 != null:
				hud1.call("show_message", "You feel something subtle shift inside you.", 2.5)
			return

	# If no explicit target, maybe we're at a shore trying to sail
	var world_node: Node = get_tree().get_first_node_in_group("world")
	if world_node != null and world_node.has_method("is_shore") and world_node.call("is_shore", global_position):
		if not GameState.raft_unlocked:
			var hud2 := _get_hud()
			if hud2 != null:
				hud2.call("show_message", "You need a raft to sail. Press R to build one.", 3.0)
			return

		var main_world: Node = get_tree().root.get_node("Main")
		if main_world != null and main_world.has_method("travel_to_new_island"):
			main_world.travel_to_new_island()


func _try_craft_raft() -> void:
	if GameState.raft_unlocked:
		var hud0 := _get_hud()
		if hud0 != null:
			hud0.call("show_message", "You already built a raft.", 2.0)
		return

	var inv: Node = get_node("/root/Inventory")
	var has: bool = bool(inv.call("has_items", RAFT_COST))
	if not has:
		var hud1 := _get_hud()
		if hud1 != null:
			hud1.call("show_message", "Need 20 wood + 10 fiber to build a raft.", 3.0)
		return

	inv.call("consume_items", RAFT_COST)
	GameState.raft_unlocked = true

	var save: Node = get_node("/root/SaveManager")
	save.call("save_game")

	var hud2 := _get_hud()
	if hud2 != null:
		hud2.call("show_message", "You built a small raft. You can sail from the shore now.", 3.0)


func _get_hud() -> Node:
	var main: Node = get_tree().root.get_node("Main")
	if main == null:
		return null
	if main.has_node("HUD"):
		return main.get_node("HUD")
	return null
