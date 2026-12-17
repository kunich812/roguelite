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
    print("=== Vertical slice boot (death-core build) ===")
    print("Space — бой · WASD — движение · ЛКМ — выстрел · L — тест-добыча (отладка)")

func _process(_delta: float) -> void:
    _refresh_hud()

func _refresh_hud() -> void:
    var inv := "открыт" if GameLoop.is_inventory_open_allowed() else "ЗАКРЫТ"
    var p := get_node_or_null("Player")
    var hp_txt := "?"
    var wname := "нет оружия"
    if p:
        hp_txt = str(int(p.hp))
        if p.weapon:
            wname = p.weapon.display_name
    _hud.text = "Фаза: %s  инв: %s  HP: %s  оружие: %s\nДобыча забега: %s предм. / %s валюты (горит)   Мета: %s (не горит)\nSpace — бой · WASD — движение · ЛКМ — выстрел · L — тест-добыча" % [GameLoop.phase_name(), inv, hp_txt, wname, RunState.run_loot.size(), RunState.run_currency, RunState.meta_currency]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        if GameLoop.phase == GameLoop.Phase.PREP:
            GameLoop.enter_combat()
            print(">>> БОЙ НАЧАЛСЯ <<<")
        elif GameLoop.phase == GameLoop.Phase.COMBAT:
            GameLoop.enter_reward()
            print(">>> БОЙ ЗАКОНЧЕН <<<")
    elif event.is_action_pressed("debug_loot"):
        RunState.add_run_currency(5)
        RunState.add_run_loot("тест-предмет")
        print("Отладка: +добыча забега (сгорит при смерти)")