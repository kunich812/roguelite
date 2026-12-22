extends CharacterBody2D

@export var speed: float = 100.0
@export var health: float = 40.0
var _dead := false
var _hit_cooldown := 0.0
const PICKUP := preload("res://scenes/Pickup.tscn")

func _ready() -> void:
    add_to_group("enemy")
    z_index = 20
    var hit := Area2D.new()
    hit.name = "HitBox"
    var col := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 26.0
    col.shape = shape
    hit.add_child(col)
    add_child(hit)
    hit.body_entered.connect(_on_hit_body)

func _physics_process(delta: float) -> void:
    _hit_cooldown = maxf(0.0, _hit_cooldown - delta)
    if GameLoop.phase == GameLoop.Phase.COMBAT:
        var player := get_tree().get_first_node_in_group("player") as Node2D
        if player:
            var direction := (player.global_position - global_position).normalized()
            velocity = direction * speed
            move_and_slide()

func _on_hit_body(body: Node2D) -> void:
    if _dead or _hit_cooldown > 0.0:
        return
    if body.is_in_group("player") and body.has_method("take_damage"):
        _hit_cooldown = 0.8
        body.take_damage(10.0)

func take_damage(amount: float) -> void:
    if _dead:
        return
    health -= amount
    print("Враг получил урон:", amount, " HP:", health)
    if health <= 0:
        die()

func die() -> void:
    if _dead:
        return
    _dead = true
    print("Враг уничтожен")
    RunState.add_meta(2)
    var pk := PICKUP.instantiate()
    pk.global_position = global_position
    get_tree().current_scene.add_child.call_deferred(pk)
    queue_free()