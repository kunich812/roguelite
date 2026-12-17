extends CharacterBody2D

@export var speed: float = 100.0
@export var health: float = 50.0

func _physics_process(_delta: float) -> void:
    if GameLoop.phase == GameLoop.Phase.COMBAT:
        var player := get_tree().get_first_node_in_group("player") as Node2D
        if player:
            var direction := (player.global_position - global_position).normalized()
            velocity = direction * speed
            move_and_slide()

func take_damage(amount: float) -> void:
    health -= amount
    print("Враг получил урон:", amount, " HP:", health)
    if health <= 0:
        die()

func die() -> void:
    print("Враг уничтожен")
    queue_free()