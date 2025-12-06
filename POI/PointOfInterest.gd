extends Area2D

@export var poi_type: String = "shrine"

func _ready() -> void:
    add_to_group("poi")
