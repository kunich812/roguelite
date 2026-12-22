extends Node2D

signal player_entered(room: Node2D)

const HALF := Vector2(300, 200)
const DOOR_HALF := 60.0
const THICK := 20.0

var index: int = 0
var cleared: bool = false
var _door_shapes: Array[CollisionShape2D] = []
var _door_visuals: Array[ColorRect] = []

func _ready() -> void:
    var floor_rect := ColorRect.new()
    floor_rect.color = Color(0.28, 0.28, 0.30)
    floor_rect.position = -HALF
    floor_rect.size = HALF * 2.0
    add_child(floor_rect)

    var walls := StaticBody2D.new()
    add_child(walls)
    _wall(walls, Vector2(0, -HALF.y - THICK / 2.0), Vector2(HALF.x * 2.0 + THICK * 2.0, THICK))
    _wall(walls, Vector2(0, HALF.y + THICK / 2.0), Vector2(HALF.x * 2.0 + THICK * 2.0, THICK))
    var seg_h := HALF.y - DOOR_HALF
    for side in [-1.0, 1.0]:
        _wall(walls, Vector2(side * (HALF.x + THICK / 2.0), -(DOOR_HALF + seg_h / 2.0)), Vector2(THICK, seg_h))
        _wall(walls, Vector2(side * (HALF.x + THICK / 2.0), (DOOR_HALF + seg_h / 2.0)), Vector2(THICK, seg_h))

    _marker("SpawnPoint", Vector2(-200, 0), false)
    _marker("EnemySpawn1", Vector2(100, -100), true)
    _marker("EnemySpawn2", Vector2(100, 100), true)
    _marker("DoorL", Vector2(-HALF.x, 0), false)
    _marker("DoorR", Vector2(HALF.x, 0), false)
    _build_doors()
    _build_entry_area()

func _marker(n: String, pos: Vector2, is_spawn: bool) -> void:
    var m := Marker2D.new()
    m.name = n
    m.position = pos
    add_child(m)
    if is_spawn:
        m.add_to_group("enemy_spawn")

func _wall(parent: Node, center: Vector2, size: Vector2) -> void:
    var cs := CollisionShape2D.new()
    var rs := RectangleShape2D.new()
    rs.size = size
    cs.shape = rs
    cs.position = center
    parent.add_child(cs)
    var vis := ColorRect.new()
    vis.color = Color(0.12, 0.12, 0.14)
    vis.position = center - size / 2.0
    vis.size = size
    parent.add_child(vis)

func _build_doors() -> void:
    var body := StaticBody2D.new()
    body.name = "DoorLocks"
    add_child(body)
    for side in [-1.0, 1.0]:
        var center := Vector2(side * (HALF.x + THICK / 2.0), 0)
        # Порог проёма: читается как проход, а не дыра в стене.
        var threshold := ColorRect.new()
        threshold.color = Color(0.20, 0.20, 0.22)
        threshold.position = center - Vector2(THICK, DOOR_HALF * 2.0) / 2.0
        threshold.size = Vector2(THICK, DOOR_HALF * 2.0)
        body.add_child(threshold)
        var cs := CollisionShape2D.new()
        var rs := RectangleShape2D.new()
        rs.size = Vector2(THICK, DOOR_HALF * 2.0)
        cs.shape = rs
        cs.position = center
        cs.disabled = true
        body.add_child(cs)
        _door_shapes.append(cs)
        var vis := ColorRect.new()
        vis.color = Color(0.75, 0.15, 0.15)
        vis.position = center - rs.size / 2.0
        vis.size = rs.size
        vis.z_index = 5
        vis.visible = false
        body.add_child(vis)
        _door_visuals.append(vis)

func lock_doors() -> void:
    for cs in _door_shapes:
        cs.disabled = false
    for v in _door_visuals:
        v.visible = true

func unlock_doors() -> void:
    for cs in _door_shapes:
        cs.disabled = true
    for v in _door_visuals:
        v.visible = false

func _build_entry_area() -> void:
    var area := Area2D.new()
    area.name = "EntryArea"
    var cs := CollisionShape2D.new()
    var rs := RectangleShape2D.new()
    rs.size = HALF * 2.0 - Vector2(40, 40)
    cs.shape = rs
    area.add_child(cs)
    add_child(area)
    area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        player_entered.emit(self)