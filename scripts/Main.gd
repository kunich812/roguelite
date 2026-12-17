extends Node2D

var _hud: Label

func _ready() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _hud = Label.new()
    _hud.position = Vector2(16, 12)
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(_hud)
    GameLoop.phase_changed.connect(_on_phase_changed)
    _refresh_hud()
    print("=== Vertical slice boot (HUD build) ===")
    print("Space — бой/пауза, WASD — движение, ЛКМ — выстрел")

func _on_phase_changed(_p: GameLoop.Phase) -> void:
    _refresh_hud()

func _refresh_hud() -> void:
    var inv := "открыт" if GameLoop.is_inventory_open_allowed() else "ЗАКРЫТ"
    var w := get_node_or_null("Player")
    var wname := "нет оружия"
    if w and w.weapon:
        wname = "%s (урон %s)" % [w.weapon.display_name, w.weapon.effective_base_damage()]
    _hud.text = "Фаза: %s   инвентарь: %s   оружие: %s\nSpace — начать/закончить бой · WASD — движение · ЛКМ — выстрел" % [GameLoop.phase_name(), inv, wname]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        if GameLoop.phase == GameLoop.Phase.PREP:
            GameLoop.enter_combat()
            print(">>> БОЙ НАЧАЛСЯ <<<")
        elif GameLoop.phase == GameLoop.Phase.COMBAT:
            GameLoop.enter_reward()
            print(">>> БОЙ ЗАКОНЧЕН <<<")