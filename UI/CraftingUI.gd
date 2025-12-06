extends CanvasLayer

@onready var txt: Label = $Panel/VBox/Text
@onready var btn: Button = $Panel/VBox/Craft

const COST: int = 20

func _ready() -> void:
    btn.pressed.connect(_craft)
    Inventory.inventory_changed.connect(_update)
    _update()

func _update() -> void:
    if GameState.raft_unlocked:
        txt.text = "Raft built. Walk to shore or dock + press [E]."
        btn.disabled = true
        return
    var w := Inventory.get_amount("wood")
    txt.text = "Raft cost: %d wood (you have %d)" % [COST, w]
    btn.disabled = w < COST

func _craft() -> void:
    var w := Inventory.get_amount("wood")
    if w < COST:
        return
    Inventory.remove_item("wood", COST)
    GameState.raft_unlocked = true
    SaveManager.save_game()
    _update()
