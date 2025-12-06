extends CanvasLayer

@onready var box: VBoxContainer = $Panel/VBox/Items

func _ready() -> void:
    Inventory.inventory_changed.connect(_update)
    _update()

func _update() -> void:
    for c in box.get_children():
        c.queue_free()
    var items := Inventory.get_items()
    for k in items.keys():
        var lbl := Label.new()
        lbl.text = "%s: %d" % [k.capitalize(), Inventory.get_amount(k)]
        box.add_child(lbl)
