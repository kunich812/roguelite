extends CharacterBody2D

@export var speed: float = 200.0
@export var weapon: WeaponData

func _ready() -> void:
    add_to_group("player")

func _physics_process(delta: float) -> void:
    if GameLoop.phase == GameLoop.Phase.COMBAT:
        var direction := Vector2.ZERO
        direction.x = Input.get_axis("move_left", "move_right")
        direction.y = Input.get_axis("move_up", "move_down")
        velocity = direction.normalized() * speed
        move_and_slide()

        if Input.is_action_just_pressed("shoot"):
            shoot()

func shoot() -> void:
    if weapon == null:
        return
    var mouse_pos := get_global_mouse_position()
    var dir := (mouse_pos - global_position).normalized()

    var bullet := preload("res://scenes/Bullet.tscn").instantiate()
    bullet.global_position = global_position + dir * 20.0
    bullet.direction = dir
    bullet.damage = weapon.effective_base_damage()
    bullet.max_range = weapon.range
    get_tree().current_scene.add_child(bullet)