extends Node2D

const LEN := 200.0
const DOOR_HALF := 60.0
const THICK := 20.0

func _ready() -> void:
    var floor_rect := ColorRect.new()
    floor_rect.color = Color(0.20, 0.20, 0.22)
    floor_rect.position = Vector2(-LEN / 2.0, -DOOR_HALF)
    floor_rect.size = Vector2(LEN, DOOR_HALF * 2.0)
    add_child(floor_rect)
    var walls := StaticBody2D.new()
    add_child(walls)
    _wall(walls, Vector2(0, -DOOR_HALF - THICK / 2.0), Vector2(LEN, THICK))
    _wall(walls, Vector2(0, DOOR_HALF + THICK / 2.0), Vector2(LEN, THICK))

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