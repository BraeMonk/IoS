extends Control


func _process(delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var world: Node = get_tree().get_first_node_in_group("world")
	if world == null:
		return

	var player: Node = get_tree().root.get_node("Main/Player")
	if player == null:
		return

	var info = world.call("get_map_info")
	if typeof(info) != TYPE_DICTIONARY:
		return

	var width: int = int(info.get("width", 64))
	var height: int = int(info.get("height", 64))
	var base_radius: int = int(info.get("base_radius", 20))
	if base_radius <= 0:
		base_radius = 1

	var center_cell: Vector2 = Vector2(width / 2.0, height / 2.0)
	var ground: TileMap = world.get_node("Ground")
	var player_cell_vec: Vector2 = ground.local_to_map(player.global_position)

	var rect_size: Vector2 = size
	var center_px: Vector2 = rect_size * 0.5
	var r: float = min(rect_size.x, rect_size.y) * 0.4

	# Island circle
	draw_circle(center_px, r + 2.0, Color(0.05, 0.1, 0.05, 0.9))
	draw_circle(center_px, r, Color(0.15, 0.3, 0.15, 0.8))

	# Player dot
	var rel: Vector2 = Vector2(
		player_cell_vec.x - center_cell.x,
		player_cell_vec.y - center_cell.y
	)
	rel = rel / float(base_radius) * r
	var player_px: Vector2 = center_px + rel

	draw_circle(player_px, 3.0, Color(1.0, 1.0, 0.0, 1.0))
