extends Node2D

const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const ROOM_SCENE := preload("res://rooms/RoomTemplate.tscn")
const CONNECTOR_SCENE := preload("res://rooms/Connector.tscn")
const BUFF_PICKUP_SCENE := preload("res://scenes/BuffPickup.tscn")

const BUFF_POOL := [
    preload("res://resources/buffs/buff_damage_20.tres"),
    preload("res://resources/buffs/buff_damage_30.tres"),
    preload("res://resources/buffs/buff_damage_50.tres"),
]

const ROOM_SPACING := 800.0

var _hud: Label
var _ui_layer: CanvasLayer
var _rooms: Array = []
var _current_room_index: int = 0

func _ready() -> void:
    _ui_layer = CanvasLayer.new()
    _ui_layer.layer = 10
    add_child(_ui_layer)
    _hud = Label.new()
    _hud.position = Vector2(16, 12)
    _hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _hud.add_theme_font_size_override("font_size", 18)
    _ui_layer.add_child(_hud)
    _build_dungeon()
    RunState.run_reset.connect(_reset_run)
    get_node("Player").global_position = _rooms[0].get_node("SpawnPoint").global_position
    _ignore_world_mouse(self)
    print("=== Vertical slice boot (portal build) ===")
    print("Space — первый бой · вход в боевую — бой · WASD всегда · ЛКМ в бою · L — добыча · M/Shift+M — мета")

func _ignore_world_mouse(node: Node) -> void:
    if node is CanvasLayer:
        return
    if node is Control:
        node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    for c in node.get_children():
        _ignore_world_mouse(c)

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
            _attach_safe_zone(conn)
    print("Данжен построен: 3 комнаты + 2 коннектора (коннекторы = безопасная зона)")

func _attach_safe_zone(conn: Node2D) -> void:
    var area := Area2D.new()
    area.name = "SafeZoneTrigger"
    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(260.0, 220.0)
    col.shape = shape
    area.add_child(col)
    conn.add_child(area)
    area.body_entered.connect(_on_safe_entered)
    area.body_exited.connect(_on_safe_exited)

func _on_safe_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        GameLoop.enter_connector()
        print(">>> КОННЕКТОР <<< инвентарь открыт (безопасная зона)")

func _on_safe_exited(body: Node2D) -> void:
    if body.is_in_group("player"):
        GameLoop.exit_connector()
        print(">>> ВЫХОД ИЗ КОННЕКТОРА <<<")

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
        _finish_room(_rooms[_current_room_index])

func _finish_room(room: Node2D) -> void:
    room.cleared = true
    room.unlock_doors()
    GameLoop.enter_reward()
    _spawn_buff_pickup(room)
    if room.index == _rooms.size() - 1:
        _spawn_portal(room)
        print(">>> ДАНЖЕН ПРОЙДЕН <<< портал открыт: войди в фиолетовый квадрат — начнётся новый круг")
    else:
        print(">>> КОМНАТА ЗАЧИЩЕНА <<< двери открыты — иди в следующую комнату")

func _spawn_portal(room: Node2D) -> void:
    var portal := Area2D.new()
    portal.name = "Portal"
    portal.add_to_group("portal")
    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(60.0, 60.0)
    col.shape = shape
    portal.add_child(col)
    var vis := ColorRect.new()
    vis.color = Color(0.6, 0.2, 0.9, 0.8)
    vis.size = Vector2(60.0, 60.0)
    vis.position = Vector2(-30.0, -30.0)
    portal.add_child(vis)
    room.add_child(portal)
    portal.position = room.get_node("SpawnPoint").position + Vector2(0.0, 70.0)
    _ignore_world_mouse(portal)
    portal.body_entered.connect(_on_portal_entered)

func _on_portal_entered(body: Node2D) -> void:
    if not body.is_in_group("player"):
        return
    print(">>> НОВЫЙ КРУГ <<< добыча сохранена, комнаты перезаряжены, бафы сгорели")
    _rearm_dungeon.call_deferred()

func _refresh_hud() -> void:
    var inv := "открыт" if GameLoop.is_inventory_open_allowed() else "ЗАКРЫТ"
    var p := get_node_or_null("Player")
    var hp_txt := "?"
    var wname := "нет оружия"
    var buffs_txt := "бафы: нет"
    if p:
        hp_txt = str(int(p.hp))
        if p.weapon:
            wname = p.weapon.display_name
        if p.buffs.size() > 0:
            var names: Array = []
            for b in p.buffs:
                names.append(b.display_name)
            buffs_txt = "бафы: %s (x%.2f)" % [", ".join(names), p.get_buff_multiplier()]
    var enemies := get_tree().get_nodes_in_group("enemy").size()
    var hint := ""
    match GameLoop.phase:
        GameLoop.Phase.PREP:
            hint = "Space — первый бой"
        GameLoop.Phase.COMBAT:
            hint = "двери заперты — зачисти комнату"
        GameLoop.Phase.REWARD:
            if get_tree().get_nodes_in_group("portal").size() > 0:
                hint = "войди в портал в комнате 3"
            else:
                hint = "иди в следующую комнату"
    _hud.text = "Фаза: %s  инв: %s  HP: %s  врагов: %s  комната: %s/3  оружие: %s\nДобыча: %s предм. / %s вал. (горит)  Мета: %s (не горит)  %s\n%s · WASD · ЛКМ · L — добыча" % [GameLoop.phase_name(), inv, hp_txt, enemies, _current_room_index + 1, wname, RunState.run_loot.size(), RunState.run_currency, RunState.meta_currency, buffs_txt, hint]

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("start_combat"):
        match GameLoop.phase:
            GameLoop.Phase.PREP:
                var room := _room_at_player()
                if room and not room.cleared:
                    _start_combat.call_deferred(room)
                else:
                    print("Первый бой — Space в стартовой, или войди в боевую")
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
            _ignore_world_mouse(e)

func _force_exit_combat() -> void:
    for enemy in get_tree().get_nodes_in_group("enemy"):
        enemy.queue_free()
    _finish_room(_rooms[_current_room_index])
    print(">>> БОЙ ЗАКОНЧЕН (вручную) <<<")

func _spawn_buff_pickup(room: Node2D) -> void:
    var res: BuffData = BUFF_POOL[randi() % BUFF_POOL.size()]
    var bp := BUFF_PICKUP_SCENE.instantiate()
    bp.buff = res
    bp.global_position = room.get_node("SpawnPoint").global_position + Vector2(40.0, 0)
    add_child(bp)
    _ignore_world_mouse(bp)
    print(">>> БАФ ВЫПАЛ <<< %s — фиолетовый квадрат, подбери" % res.display_name)

func _reset_run() -> void:
    _close_all_ui()
    _rearm_dungeon.call_deferred()

func _rearm_dungeon() -> void:
    _close_all_ui()
    for enemy in get_tree().get_nodes_in_group("enemy"):
        enemy.queue_free()
    for pk in get_tree().get_nodes_in_group("pickup"):
        pk.queue_free()
    for bp in get_tree().get_nodes_in_group("buff_pickup"):
        bp.queue_free()
    for pt in get_tree().get_nodes_in_group("portal"):
        pt.queue_free()
    for r in _rooms:
        r.cleared = false
        r.unlock_doors()
    _current_room_index = 0
    var p := get_node("Player")
    p.buffs.clear()
    p.global_position = _rooms[0].get_node("SpawnPoint").global_position
    GameLoop.enter_prep()

func _close_all_ui() -> void:
    for node in get_tree().get_nodes_in_group("run_ui"):
        node.queue_free()
    for child in _ui_layer.get_children():
        if child == _hud:
            continue
        child.queue_free()