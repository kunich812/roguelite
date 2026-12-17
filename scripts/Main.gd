extends Node2D

func _ready() -> void:
    print("=== Vertical slice boot ===")
    print("Фаза:", GameLoop.phase_name(), " | инвентарь открыт? ", GameLoop.is_inventory_open_allowed())
    print("Управление: WASD = движение, ЛКМ = стрельба, ПРОБЕЛ = начать бой")

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        if GameLoop.phase == GameLoop.Phase.PREP:
            GameLoop.enter_combat()
            print(">>> БОЙ НАЧАЛСЯ <<<")
        elif GameLoop.phase == GameLoop.Phase.COMBAT:
            GameLoop.enter_reward()
            print(">>> БОЙ ЗАКОНЧЕН <<<")