extends CharacterBody2D

@export var speed: float = 200.0
@export var max_hp: float = 100.0
@export var weapon: WeaponData
var buffs: Array = []  # макс 2 элемента, тип BuffData

var hp: float = 100.0

func _ready() -> void:
    add_to_group("player")
    z_index = 30
    hp = max_hp
    if weapon == null:
        weapon = WeaponData.new()

func _physics_process(_delta: float) -> void:
    # Канон: в бою закрыт ИНВЕНТАРЬ, не ноги. Движение всегда.
    var direction := Vector2.ZERO
    direction.x = Input.get_axis("move_left", "move_right")
    direction.y = Input.get_axis("move_up", "move_down")
    velocity = direction.normalized() * speed
    move_and_slide()
    if Input.is_action_just_pressed("shoot") and not (get_viewport().gui_get_hovered_control() is BaseButton):
        if GameLoop.phase == GameLoop.Phase.COMBAT:
            shoot()
        else:
            print("ЛКМ вне боя — стрельба только в COMBAT")

func shoot() -> void:
    if weapon == null:
        return
    var dir := (get_global_mouse_position() - global_position).normalized()
    var bullet := preload("res://scenes/Bullet.tscn").instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = global_position + dir * 20.0
    bullet.direction = dir
    bullet.damage = effective_damage()
    bullet.max_range = weapon.attack_range

func take_damage(amount: float) -> void:
    hp -= amount
    print("Игрок получил урон:", amount, " HP:", hp)
    if hp <= 0:
        die()

func die() -> void:
    RunState.on_player_death()
    hp = max_hp
    print("Новый забег: HP восстановлен, данжен сброшен")
func get_buff_multiplier() -> float:
    var mult := 1.0
    for b in buffs:
        mult *= b.damage_multiplier
    return mult

func effective_damage() -> float:
    if weapon == null:
        return 0.0
    return weapon.effective_base_damage() * get_buff_multiplier()

func try_add_buff(buff: BuffData) -> void:
    if buffs.size() < 2:
        buffs.append(buff)
        print("БАФ добавлен:", buff.display_name, " (слотов:", buffs.size(), "/2)")
    else:
        print("БАФОВ МАКСИМУМ (2/2) — выбери замену или откажись")
        # TODO: UI замены бафа (следующий слой)