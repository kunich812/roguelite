extends Node2D

const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const SPAWN_POINTS: Array[Vector2] = [Vector2(900, 360), Vector2(380, 220), Vector2(900, 520)]

var _hud: Label
var _next_spawn: int = 0

func _ready() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _hud = Label.new()
    _hud.position = Vector2(16, 12)
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(_hud)
    print("=== Vertical slice boot (loop build) ===")
    print("Space — бой/след.волна · WASD · ЛКМ · L — тест-добыча")

func _process(_delta: float) -> void:
    _refresh_hud()
    if GameLoop.phase == GameLoop.Phase.COMBAT and get_tree().get_nodes_in_group("enemy").is_empty():
        GameLoop.enter_reward()
        print(">>> КОМНАТА ЗАЧИЩЕНА <<< Space — следующий бой")

func _refresh_hud() -> void:
    var inv := "открыт" if GameLoop.is_inventory_open_allowed() else "ЗАКРЫТ"
    var p := get_node_or_null("Player")
    var hp_txt := "?"
    var wname := "нет оружия"
    if p:
        hp_txt = str(int(p.hp))
        if p.weapon:
            wname = p.weapon.display_name
    var enemies := get_tree().get_nodes_in_group("enemy").size()
    _hud.text = "Фаза: %s  инв: %s  HP: %s  врагов: %s  оружие: %s\nДобыча забега: %s предм. / %s валюты (горит)   Мета: %s (не горит)\nSpace — бой/след. · WASD · ЛКМ · L — тест-добыча" % [GameLoop.phase_name(), inv, hp_txt, enemies, wname, RunState.run_loot.size(), RunState.run_currency, RunState.meta_currency]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        match GameLoop.phase:
            GameLoop.Phase.PREP:
                GameLoop.enter_combat()
                print(">>> БОЙ НАЧАЛСЯ <<<")
            GameLoop.Phase.COMBAT:
                GameLoop.enter_reward()
                print(">>> БОЙ ЗАКОНЧЕН (вручную) <<<")
            GameLoop.Phase.REWARD:
                _spawn_enemy()
                GameLoop.enter_combat()
                print(">>> СЛЕДУЮЩИЙ БОЙ <<<")
    elif event.is_action_pressed("debug_loot"):
        RunState.add_run_currency(5)
        RunState.add_run_loot("тест-предмет")
        print("Отладка: +добыча забега (сгорит при смерти)")

func _spawn_enemy() -> void:
    var e := ENEMY_SCENE.instantiate()
    e.position = SPAWN_POINTS[_next_spawn % SPAWN_POINTS.size()]
    _next_spawn += 1
    add_child(e)