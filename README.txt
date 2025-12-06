Typed fix for Step 2 singleton access.

Drop these scripts over your existing Step2 project:
- project.godot (optional)
- Singletons/GameState.gd
- Singletons/Inventory.gd
- Singletons/SaveManager.gd
- DayNightController.gd
- Main.gd
- World.gd
- Player.gd

Key change:
All @onready singleton vars now have explicit type hints:
@onready var GameState: Node = get_node("/root/GameState")

This prevents the "variable type inferred from Variant" warning
from being treated as an error in strict GDScript mode.
