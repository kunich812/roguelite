extends CharacterBody2D

@export var speed: float = 200.0
@export var max_hp: float = 100.0
@export var weapon: WeaponData
var hp: float = 100.0
var buffs: Array[BuffData] = []  # макс 2, тип BuffData; горят при смерти и при новом круге

func _ready() -> void:
    add_to_group("player")
    z_index = 30
    hp = max_hp
    if weapon == null:
        weapon = WeaponData.new()

func _physics_process(_delta: float) -> void:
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
        print("БАФ добавлен: %s (слотов: %s/2, множитель: x%.2f)" % [buff.display_name, buffs.size(), get_buff_multiplier()])
    else:
        print("БАФОВ МАКСИМУМ (2/2): открываю UI замены")
        _open_replace_popup(buff)

func _open_replace_popup(new_buff: BuffData) -> void:
    var popup := preload("res://scenes/BuffReplacePopup.tscn").instantiate()
    popup.setup(new_buff, buffs)
    popup.buff_replaced.connect(_on_buff_replaced)
    popup.buff_rejected.connect(_on_buff_rejected)
    get_tree().current_scene.add_child(popup)

func _on_buff_replaced(new_buff: BuffData, index: int) -> void:
    var old_name: String = buffs[index].display_name
    buffs[index] = new_buff
    print("БАФ заменён: %s → %s (множитель: x%.2f)" % [old_name, new_buff.display_name, get_buff_multiplier()])

func _on_buff_rejected() -> void:
    print("БАФ отклонён: слоты остались прежними")

func take_damage(amount: float) -> void:
    hp -= amount
    print("Игрок получил урон:", amount, " HP:", hp)
    if hp <= 0:
        die()

func die() -> void:
    buffs.clear()
    RunState.on_player_death()
    hp = max_hp
    print("Новый забег: HP восстановлен, бафы и добыча сгорели")