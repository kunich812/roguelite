extends Node2D

func _ready() -> void:
    print("=== Vertical slice boot ===")
    print("Фаза:", GameLoop.phase_name(), " | инвентарь открыт? ", GameLoop.is_inventory_open_allowed())
    GameLoop.enter_combat()
    print("Фаза:", GameLoop.phase_name(), " | инвентарь открыт? ", GameLoop.is_inventory_open_allowed())
    GameLoop.enter_reward()
    print("Фаза:", GameLoop.phase_name(), " | инвентарь открыт? ", GameLoop.is_inventory_open_allowed())