extends CanvasModulate

@onready var GameState: Node = get_node("/root/GameState")

func _process(delta: float) -> void:
    var gs = GameState
    if gs == null:
        return

    var day_len: float = max(gs.day_length_seconds, 1.0)
    gs.time_of_day += (24.0 / day_len) * delta

    if gs.time_of_day >= 24.0:
        gs.time_of_day -= 24.0

    modulate = _color_for_time(gs.time_of_day)


func _color_for_time(t: float) -> Color:
    if t < 6.0:
        var k: float = t / 6.0
        return Color(0.25 + 0.25 * k, 0.3 + 0.25 * k, 0.4 + 0.2 * k, 1.0)
    elif t < 12.0:
        var k: float = (t - 6.0) / 6.0
        return Color(0.5 + 0.3 * k, 0.55 + 0.35 * k, 0.5 + 0.2 * k, 1.0)
    elif t < 18.0:
        var k: float = (t - 12.0) / 6.0
        return Color(0.8, 0.9 - 0.2 * k, 0.7 - 0.1 * k, 1.0)
    else:
        var k: float = (t - 18.0) / 6.0
        return Color(0.5 - 0.25 * k, 0.55 - 0.25 * k, 0.6 + 0.2 * k, 1.0)
