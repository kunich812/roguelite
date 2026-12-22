extends CharacterBody2D

@export var speed: float = 200.0
@export var max_hp: float = 100.0
@export var weapon: WeaponData

var hp: float = 100.0

func _ready() -> void:
    add_to_group("player")
    z_index = 30
    hp = max_hp
    if weapon == null:
        weapon = WeaponData.new()

func _physics_process(_delta: float) -> void:
    if Input.is_action_just_pressed("shoot"):
        if GameLoop.phase == GameLoop.Phase.COMBAT:
            shoot()
        else:
            print("ЛКМ вне боя — жми Space")
    if GameLoop.phase != GameLoop.Phase.COMBAT:
        return
    var direction := Vector2.ZERO
    direction.x = Input.get_axis("move_left", "move_right")
    direction.y = Input.get_axis("move_up", "move_down")
    velocity = direction.normalized() * speed
    move_and_slide()

func shoot() -> void:
    if weapon == null:
        return
    var dir := (get_global_mouse_position() - global_position).normalized()
    var bullet := preload("res://scenes/Bullet.tscn").instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = global_position + dir * 20.0
    bullet.direction = dir
    bullet.damage = weapon.effective_base_damage()
    bullet.max_range = weapon.attack_range

func take_damage(amount: float) -> void:
    hp -= amount
    print("Игрок получил урон:", amount, " HP:", hp)
    if hp <= 0:
        die()

func die() -> void:
    RunState.on_player_death()
    hp = max_hp
    GameLoop.enter_prep()
    print("Новый забег: HP восстановлен, фаза PREP")