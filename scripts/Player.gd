extends CharacterBody2D

@export var speed: float = 200.0
@export var weapon: WeaponData

func _ready() -> void:
    add_to_group("player")
    if weapon == null:
        weapon = WeaponData.new()
        print("Player: weapon был null, создан fallback ", weapon.display_name)

func _physics_process(_delta: float) -> void:
    if Input.is_action_just_pressed("shoot"):
        if GameLoop.phase == GameLoop.Phase.COMBAT:
            shoot()
        else:
            print("ЛКМ вне боя (фаза ", GameLoop.phase_name(), ") — стрельба только в COMBAT, жми Space")
    if GameLoop.phase != GameLoop.Phase.COMBAT:
        return
    var direction := Vector2.ZERO
    direction.x = Input.get_axis("move_left", "move_right")
    direction.y = Input.get_axis("move_up", "move_down")
    velocity = direction.normalized() * speed
    move_and_slide()

func shoot() -> void:
    if weapon == null:
        print("shoot: weapon NULL — это баг wiring")
        return
    var dir := (get_global_mouse_position() - global_position).normalized()
    var bullet := preload("res://scenes/Bullet.tscn").instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = global_position + dir * 20.0
    bullet.direction = dir
    bullet.damage = weapon.effective_base_damage()
    bullet.max_range = weapon.range
    print("shoot: ", weapon.display_name, " dmg=", bullet.damage, " dir=", dir)