extends CharacterBody2D

@export var speed: float = 100.0
@export var health: float = 50.0
@export var contact_damage: float = 10.0   # стенд-ин, калибруется
@export var attack_interval: float = 0.8

var _cooldown: float = 0.0

func _ready() -> void:
    add_to_group("enemy")

func _physics_process(delta: float) -> void:
    if GameLoop.phase != GameLoop.Phase.COMBAT:
        return
    var player := get_tree().get_first_node_in_group("player") as Node2D
    if player == null:
        return
    var to_player := player.global_position - global_position
    velocity = to_player.normalized() * speed
    move_and_slide()
    _cooldown -= delta
    if to_player.length() < 40.0 and _cooldown <= 0.0:
        _cooldown = attack_interval
        if player.has_method("take_damage"):
            player.take_damage(contact_damage)

func take_damage(amount: float) -> void:
    health -= amount
    print("Враг получил урон:", amount, " HP:", health)
    if health <= 0:
        die()

func die() -> void:
    print("Враг уничтожен")
    RunState.add_run_currency(5)   # стенд-ин добычи за бой, калибруется
    queue_free()