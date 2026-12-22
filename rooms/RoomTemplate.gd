extends Node2D

const HALF := Vector2(300, 200)
const DOOR_HALF := 60.0
const THICK := 20.0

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