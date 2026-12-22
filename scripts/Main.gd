extends Node2D

const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const ROOM_SCENE := preload("res://rooms/RoomTemplate.tscn")
const CONNECTOR_SCENE := preload("res://rooms/Connector.tscn")

var _hud: Label
var _rooms: Array[Node2D] = []
var _current_room_index: int = 0

func _ready() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _hud = Label.new()
    _hud.position = Vector2(16, 12)
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(_hud)
    print("=== Vertical slice boot (dungeon graph build) ===")
    print("Space — бой/след.комната · WASD · ЛКМ · L — тест-добыча")
    _build_dungeon()

func _build_dungeon() -> void:
    # Цепочка из 3 комнат с коннекторами (канон: стартовая → враги → магазин → босс)
    # Сейчас: стартовая (PREP) → бой → бой
    for i in range(3):
        var room := ROOM_SCENE.instantiate()
        room.position = Vector2(i * 800, 0)
        add_child(room)
        _rooms.append(room)
        
        if i < 2:
            var conn := CONNECTOR_SCENE.instantiate()
            conn.position = Vector2(i * 800 + 400, 0)
            add_child(conn)
    
    # Игрок в стартовой комнате
    var player := get_node("Player")
    player.position = _rooms[0].get_node("SpawnPoint").position
    
    print("Данжен построен: 3 комнаты + 2 коннектора")

func _process(_delta: float) -> void:
    _refresh_hud()
    if GameLoop.phase == GameLoop.Phase.COMBAT and get_tree().get_nodes_in_group("enemy").is_empty():
        GameLoop.enter_reward()
        print(">>> КОМНАТА ЗАЧИЩЕНА <<< Space — следующая комната")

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
    _hud.text = "Фаза: %s  инв: %s  HP: %s  врагов: %s  комната: %s/3  оружие: %s\nДобыча забега: %s предм. / %s валюты (горит)   Мета: %s (не горит)\nSpace — бой/след. · WASD · ЛКМ · L — тест-добыча" % [GameLoop.phase_name(), inv, hp_txt, enemies, _current_room_index + 1, wname, RunState.run_loot.size(), RunState.run_currency, RunState.meta_currency]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        match GameLoop.phase:
            GameLoop.Phase.PREP:
                _enter_room_combat()
            GameLoop.Phase.COMBAT:
                _force_exit_combat()
            GameLoop.Phase.REWARD:
                _next_room()
    elif event.is_action_pressed("debug_loot"):
        RunState.add_run_currency(5)
        RunState.add_run_loot("тест-предмет")
        print("Отладка: +добыча забега (сгорит при смерти)")

func _enter_room_combat() -> void:
    GameLoop.enter_combat()
    print(">>> БОЙ НАЧАЛСЯ (комната %s) <<<" % (_current_room_index + 1))
    var room := _rooms[_current_room_index]
    for marker in room.get_children():
        if marker.is_in_group("enemy_spawn"):
            var e := ENEMY_SCENE.instantiate()
            e.position = marker.global_position
            add_child(e)

func _force_exit_combat() -> void:
    # Фикс дыры: при ручном выходе убиваем всех врагов
    for enemy in get_tree().get_nodes_in_group("enemy"):
        enemy.queue_free()
    GameLoop.enter_reward()
    print(">>> БОЙ ЗАКОНЧЕН (вручную) <<<")

func _next_room() -> void:
    if _current_room_index < _rooms.size() - 1:
        _current_room_index += 1
        var player := get_node("Player")
        player.position = _rooms[_current_room_index].get_node("SpawnPoint").position
        _enter_room_combat()
    else:
        print(">>> ДАНЖЕН ПРОЙДЕН <<<")
        GameLoop.enter_prep()