extends Node2D

const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const ROOM_SCENE := preload("res://rooms/RoomTemplate.tscn")
const CONNECTOR_SCENE := preload("res://rooms/Connector.tscn")
const ROOM_SPACING := 800.0

var _hud: Label
var _rooms: Array = []
var _current_room_index: int = 0
var _waiting_for_cycle := false
var _cycle_trigger: Area2D = null

func _ready() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _hud = Label.new()
    _hud.position = Vector2(16, 12)
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_theme_font_size_override("font_size", 18)
    layer.add_child(_hud)
    _build_dungeon()
    RunState.run_reset.connect(_reset_run)
    get_node("Player").global_position = _rooms[0].get_node("SpawnPoint").global_position
    print("=== Vertical slice boot (free-roam build) ===")
    print("Space — первый бой в стартовой · вход в боевую комнату — бой · WASD всегда · L — добыча")

func _build_dungeon() -> void:
    for i in range(3):
        var room := ROOM_SCENE.instantiate()
        room.index = i
        room.position = Vector2(i * ROOM_SPACING, 0)
        add_child(room)
        room.player_entered.connect(_on_room_entered)
        _rooms.append(room)
        if i < 2:
            var conn := CONNECTOR_SCENE.instantiate()
            conn.position = Vector2(i * ROOM_SPACING + 400.0, 0)
            add_child(conn)
    print("Данжен построен: 3 комнаты + 2 коннектора")

func _room_at_player() -> Node2D:
    var p := get_node("Player") as Node2D
    for room in _rooms:
        var d: Vector2 = p.global_position - room.global_position
        if absf(d.x) < 300.0 and absf(d.y) < 200.0:
            return room
    return null

func _on_room_entered(room: Node2D) -> void:
    if room.cleared or room.index == 0:
        return
    if GameLoop.phase == GameLoop.Phase.COMBAT:
        return
    _start_combat.call_deferred(room)

func _process(_delta: float) -> void:
    _refresh_hud()
    if GameLoop.phase == GameLoop.Phase.COMBAT and get_tree().get_nodes_in_group("enemy").is_empty():
        var room: Node2D = _rooms[_current_room_index]
        room.cleared = true
        room.unlock_doors()
        GameLoop.enter_reward()
        if _current_room_index == _rooms.size() - 1:
            _waiting_for_cycle = true
            _activate_cycle_trigger()
            print(">>> ДАНЖЕН ПРОЙДЕН <<< собери лут и вернись в стартовую")
        else:
            print(">>> КОМНАТА ЗАЧИЩЕНА <<< двери открыты — иди в следующую комнату")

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
    var hint := ""
    match GameLoop.phase:
        GameLoop.Phase.PREP:
            hint = "Space — первый бой"
        GameLoop.Phase.COMBAT:
            hint = "двери заперты — зачисти комнату"
        GameLoop.Phase.REWARD:
            hint = "вернись в стартовую (новый круг)" if _waiting_for_cycle else "иди в следующую комнату"
    _hud.text = "Фаза: %s  инв: %s  HP: %s  врагов: %s  комната: %s/3  оружие: %s\nДобыча забега: %s предм. / %s валюты (горит)   Мета: %s (не горит)\n%s · WASD · ЛКМ · L — тест-добыча" % [GameLoop.phase_name(), inv, hp_txt, enemies, _current_room_index + 1, wname, RunState.run_loot.size(), RunState.run_currency, RunState.meta_currency, hint]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        match GameLoop.phase:
            GameLoop.Phase.PREP:
                var room := _room_at_player()
                if room and not room.cleared:
                    _start_combat.call_deferred(room)
                else:
                    print("Первый бой — Space в стартовой комнате, или просто войди в боевую")
            GameLoop.Phase.COMBAT:
                _force_exit_combat()
    elif event.is_action_pressed("debug_loot"):
        RunState.add_run_currency(5)
        RunState.add_run_loot("тест-предмет")
        print("Отладка: +добыча забега (сгорит при смерти)")

func _start_combat(room: Node2D) -> void:
    _current_room_index = room.index
    GameLoop.enter_combat()
    room.lock_doors()
    print(">>> БОЙ НАЧАЛСЯ (комната %s) <<< двери заперты" % (room.index + 1))
    for marker in room.get_children():
        if marker.is_in_group("enemy_spawn"):
            var e := ENEMY_SCENE.instantiate()
            e.global_position = marker.global_position
            add_child(e)

func _force_exit_combat() -> void:
    for enemy in get_tree().get_nodes_in_group("enemy"):
        enemy.queue_free()
    var room: Node2D = _rooms[_current_room_index]
    room.cleared = true
    room.unlock_doors()
    GameLoop.enter_reward()
    print(">>> БОЙ ЗАКОНЧЕН (вручную) <<<")

func _activate_cycle_trigger() -> void:
    if _cycle_trigger == null:
        _cycle_trigger = Area2D.new()
        _cycle_trigger.name = "CycleTrigger"
        var col := CollisionShape2D.new()
        var shape := CircleShape2D.new()
        shape.radius = 60.0
        col.shape = shape
        _cycle_trigger.add_child(col)
        _rooms[0].add_child(_cycle_trigger)
        _cycle_trigger.global_position = _rooms[0].get_node("SpawnPoint").global_position
        _cycle_trigger.body_entered.connect(_on_cycle_trigger)
    _cycle_trigger.monitoring = true
    print(">>> ТРИГГЕР АКТИВЕН <<< зайди в круг у спавна в стартовой")

func _on_cycle_trigger(body: Node2D) -> void:
    if _waiting_for_cycle and body.is_in_group("player"):
        _waiting_for_cycle = false
        _cycle_trigger.monitoring = false
        _rearm_dungeon()
        print(">>> НОВЫЙ КРУГ <<< добыча забега сохранена, комнаты перезаряжены")

func _reset_run() -> void:
    _rearm_dungeon()

func _rearm_dungeon() -> void:
    _waiting_for_cycle = false
    if _cycle_trigger != null:
        _cycle_trigger.monitoring = false
    for enemy in get_tree().get_nodes_in_group("enemy"):
        enemy.queue_free()
    for pk in get_tree().get_nodes_in_group("pickup"):
        pk.queue_free()
    for r in _rooms:
        r.cleared = false
        r.unlock_doors()
    _current_room_index = 0
    get_node("Player").global_position = _rooms[0].get_node("SpawnPoint").global_position
    GameLoop.enter_prep()