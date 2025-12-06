extends Node2D

@onready var world: Node2D = $World
@onready var player: CharacterBody2D = $Player
@onready var GameState: Node = get_node("/root/GameState")
@onready var SaveManager: Node = get_node("/root/SaveManager")

func _ready() -> void:
	SaveManager.load_game()
	if GameState.at_home:
		_load_home_island()
	else:
		_load_exploration_island(GameState.current_seed)

func _load_exploration_island(seed: int) -> void:
	GameState.at_home = false
	world.setup_with_seed(seed)
	var spawn: Node2D = world.get_node("PlayerSpawn")
	if spawn:
		player.position = spawn.global_position

func _load_home_island() -> void:
	GameState.at_home = true
	world.setup_home_island()
	var spawn: Node2D = world.get_node("PlayerSpawn")
	if spawn:
		player.position = spawn.global_position

func travel_to_new_island() -> void:
	GameState.last_seed = GameState.current_seed
	GameState.current_seed += 1
	SaveManager.save_game()
	_reload_world_for_seed(GameState.current_seed, false)

func travel_to_home_island() -> void:
	GameState.last_seed = GameState.current_seed
	SaveManager.save_game()
	_reload_world_for_seed(GameState.home_seed, true)

func travel_back_from_home() -> void:
	GameState.current_seed = GameState.last_seed
	SaveManager.save_game()
	_reload_world_for_seed(GameState.current_seed, false)

func _reload_world_for_seed(seed: int, go_home: bool) -> void:
	var old: Node2D = world
	remove_child(old)
	old.queue_free()

	var ws: Node2D = preload("res://World.tscn").instantiate()
	add_child(ws)
	ws.name = "World"
	world = ws

	if go_home:
		_load_home_island()
	else:
		_load_exploration_island(seed)
