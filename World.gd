extends Node2D

@onready var ground: TileMap = $Ground
@onready var rc: Node2D = $ResourceContainer
@onready var poi_container: Node2D = $POIContainer
@onready var spawn: Marker2D = $PlayerSpawn
@onready var GameState: Node = get_node("/root/GameState")

@export var width: int = 64
@export var height: int = 64
@export var base_radius: int = 20

# --- TILE IDS (defaults assume you added sources in this order) ---
# 0: water_shallow.png
# 1: grass_main.png
# 2: sand.png
# 3: dirt.png
# 4: dirt_path.png
@export var water_id: int = 0
@export var grass_id: int = 1
@export var sand_id: int = 2
@export var dirt_id: int = 3
@export var path_id: int = 4  # if < 0, will fall back to dirt_id

var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("world")


func setup_with_seed(seed: int) -> void:
	rng.seed = seed
	_pick_biome()
	_generate_island()
	_apply_sand_rim()
	_scatter_resources()
	_scatter_pois()
	_carve_basic_paths()


func setup_home_island() -> void:
	rng.seed = (GameState as Node).home_seed
	(GameState as Node).current_biome = "lush"
	_generate_island()
	_apply_sand_rim()
	_scatter_resources()
	_place_home_dock()
	_carve_basic_paths()


func _pick_biome() -> void:
	var raw_roll: int = rng.randi()
	var roll: int = abs(raw_roll) % 4
	match roll:
		0:
			(GameState as Node).current_biome = "lush"
		1:
			(GameState as Node).current_biome = "autumn"
		2:
			(GameState as Node).current_biome = "crystal"
		3:
			(GameState as Node).current_biome = "snow"


func _generate_island() -> void:
	ground.clear()

	var c: Vector2i = Vector2i(width / 2, height / 2)

	for x in width:
		for y in height:
			var p: Vector2i = Vector2i(x, y)
			var rel: Vector2i = p - c
			var dist: float = rel.length()
			var ang: float = atan2(rel.y, rel.x)
			var jitter: float = sin(ang * 3.0) * 2.0 + rng.randf_range(-1.5, 1.5)
			var eff_r: float = float(base_radius) + jitter

			if dist < eff_r:
				ground.set_cell(0, p, grass_id, Vector2i.ZERO)
			else:
				ground.set_cell(0, p, water_id, Vector2i.ZERO)

	# spawn in island center
	spawn.position = ground.map_to_local(c)


func _apply_sand_rim() -> void:
	if sand_id < 0:
		return

	for x in width:
		for y in height:
			var cell: Vector2i = Vector2i(x, y)
			var src: int = ground.get_cell_source_id(0, cell)
			if src == grass_id and _is_adjacent_to_water(cell):
				ground.set_cell(0, cell, sand_id, Vector2i.ZERO)


func _scatter_resources() -> void:
	if is_instance_valid(rc):
		rc.queue_free()

	rc = Node2D.new()
	rc.name = "ResourceContainer"
	add_child(rc)

	var c: Vector2i = Vector2i(width / 2, height / 2)

	for i in range(40):
		var ang: float = rng.randf_range(0.0, TAU)
		var rad: int = rng.randi_range(3, base_radius - 2)
		var p: Vector2i = c + Vector2i(int(rad * cos(ang)), int(rad * sin(ang)))

		var src: int = ground.get_cell_source_id(0, p)
		if src == grass_id or src == sand_id:
			var wp: Vector2 = ground.map_to_local(p)
			_spawn_resource(wp)


func _spawn_resource(wp: Vector2) -> void:
	var r: Area2D = preload("res://ResourceNode.tscn").instantiate()
	r.position = wp

	var roll: float = rng.randf()
	if roll < 0.6:
		r.resource_type = "wood"
		r.amount = 3
	elif roll < 0.9:
		r.resource_type = "stone"
		r.amount = 2
	else:
		r.resource_type = "fiber"
		r.amount = 2

	rc.add_child(r)



func _scatter_pois() -> void:
	if is_instance_valid(poi_container):
		poi_container.queue_free()

	poi_container = Node2D.new()
	poi_container.name = "POIContainer"
	add_child(poi_container)

	var num: int = rng.randi_range(0, 2)
	var c: Vector2i = Vector2i(width / 2, height / 2)

	for i in range(num):
		var ang: float = rng.randf_range(0.0, TAU)
		var rad: int = rng.randi_range(4, base_radius - 4)
		var p: Vector2i = c + Vector2i(int(rad * cos(ang)), int(rad * sin(ang)))

		var src: int = ground.get_cell_source_id(0, p)
		if src == grass_id or src == sand_id:
			var wp: Vector2 = ground.map_to_local(p)
			var poi: Area2D = preload("res://POI/PointOfInterest.tscn").instantiate()
			poi.position = wp
			poi.poi_type = _pick_poi_type()
			poi_container.add_child(poi)


func _pick_poi_type() -> String:
	var biome: String = (GameState as Node).current_biome
	match biome:
		"lush":
			return "grove"
		"autumn":
			return "shrine"
		"crystal":
			return "crystal_pillar"
		"snow":
			return "lantern"
		_:
			return "marker"


func _place_home_dock() -> void:
	var c: Vector2i = Vector2i(width / 2, height / 2)

	for attempt in range(64):
		var ang: float = rng.randf_range(0.0, TAU)
		var rad: int = rng.randi_range(base_radius - 2, base_radius)
		var p: Vector2i = c + Vector2i(int(rad * cos(ang)), int(rad * sin(ang)))

		if ground.get_cell_source_id(0, p) == sand_id and _is_adjacent_to_water(p):
			var wp: Vector2 = ground.map_to_local(p)
			var dock: Area2D = preload("res://WorldObjects/HomeDock.tscn").instantiate()
			dock.position = wp
			add_child(dock)
			break


func _is_adjacent_to_water(cell: Vector2i) -> bool:
	var neighbors: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0),
		Vector2i(0, 1), Vector2i(0, -1)
	]

	for n in neighbors:
		var nc: Vector2i = cell + n
		if ground.get_cell_source_id(0, nc) == water_id:
			return true

	return false


func is_shore(pos: Vector2) -> bool:
	var cell: Vector2i = ground.local_to_map(pos)
	var src: int = ground.get_cell_source_id(0, cell)
	if src != grass_id and src != sand_id:
		return false
	return _is_adjacent_to_water(cell)


func _carve_basic_paths() -> void:
	var path_source: int = path_id
	if path_source < 0:
		if dirt_id < 0:
			return
		path_source = dirt_id

	# collect shore cells
	var shore_cells: Array[Vector2i] = []
	for x in width:
		for y in height:
			var cell: Vector2i = Vector2i(x, y)
			var src: int = ground.get_cell_source_id(0, cell)
			if (src == grass_id or src == sand_id) and _is_adjacent_to_water(cell):
				shore_cells.append(cell)

	if shore_cells.is_empty():
		return

	var start_cell: Vector2i = ground.local_to_map(spawn.position)
	if start_cell.x < 0 or start_cell.y < 0 or start_cell.x >= width or start_cell.y >= height:
		start_cell = Vector2i(width / 2, height / 2)

	var target_cell: Vector2i = shore_cells[rng.randi_range(0, shore_cells.size() - 1)]

	_carve_line(start_cell, target_cell, path_source)


func _carve_line(a: Vector2i, b: Vector2i, source_id: int) -> void:
	var dx: int = b.x - a.x
	var dy: int = b.y - a.y
	var steps: int = max(abs(dx), abs(dy))
	if steps == 0:
		return

	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var x: int = int(round(a.x + t * float(dx)))
		var y: int = int(round(a.y + t * float(dy)))
		var cell: Vector2i = Vector2i(x, y)

		if x < 0 or y < 0 or x >= width or y >= height:
			continue

		var src: int = ground.get_cell_source_id(0, cell)
		if src == grass_id or src == sand_id:
			ground.set_cell(0, cell, source_id, Vector2i.ZERO)

func get_map_info() -> Dictionary:
	return {
		"width": width,
		"height": height,
		"base_radius": base_radius
	}
