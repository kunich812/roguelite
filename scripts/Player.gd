extends CharacterBody2D

@export var speed: float = 200.0
@export var max_hp: float = 100.0
@export var weapon: WeaponData

var hp: float = 100.0
var buffs: Array[BuffData] = []
var _last_aim := Vector2.RIGHT
var _replace_popup: Node = null

func _ready() -> void:
    add_to_group("player")
    z_index = 30
    hp = max_hp
    if weapon == null:
        weapon = WeaponData.new()
    _ignore_world_mouse(self)

func _physics_process(_delta: float) -> void:
    var direction := Vector2.ZERO
    direction.x = Input.get_axis("move_left", "move_right")
    direction.y = Input.get_axis("move_up", "move_down")
    velocity = direction.normalized() * speed
    move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if get_viewport().gui_get_hovered_control() is BaseButton:
            return
        if GameLoop.phase == GameLoop.Phase.COMBAT:
            shoot()
        else:
            print("ЛКМ вне боя — стрельба только в COMBAT")

func shoot() -> void:
    if weapon == null:
        return
    var raw := get_global_mouse_position() - global_position
    var dir := raw.normalized() if raw.length_squared() > 0.0001 else _last_aim
    _last_aim = dir
    var bullet := preload("res://scenes/Bullet.tscn").instantiate()
    get_tree().current_scene.add_child(bullet)
    _ignore_world_mouse(bullet)
    bullet.global_position = global_position + dir * 20.0
    bullet.direction = dir
    bullet.damage = effective_damage()
    bullet.max_range = weapon.attack_range

# Мировые Control-визуалы (ColorRect-пол/стены/спрайты) не должны жрать мышь.
# UI в CanvasLayer (попапы, кнопки) — не трогаем, там перехват нужен.
func _ignore_world_mouse(node: Node) -> void:
    if node is CanvasLayer:
        return
    if node is Control:
        node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    for c in node.get_children():
        _ignore_world_mouse(c)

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
    _close_replace_popup()
    var popup := preload("res://scenes/BuffReplacePopup.tscn").instantiate()
    popup.setup(new_buff, buffs)
    popup.buff_replaced.connect(_on_buff_replaced)
    popup.buff_rejected.connect(_on_buff_rejected)
    var layer := CanvasLayer.new()
    layer.name = "BuffReplaceLayer"
    layer.layer = 20
    layer.add_to_group("run_ui")
    get_tree().current_scene.add_child(layer)
    layer.add_child(popup)
    if popup is Control:
        (popup as Control).set_anchors_preset(Control.PRESET_CENTER)
    _replace_popup = layer

func _on_buff_replaced(new_buff: BuffData, index: int) -> void:
    if index < 0 or index >= buffs.size():
        print("БАФ замена отменена: слот %s вне диапазона (массив уже изменился)" % index)
        _close_replace_popup()
        return
    var old_name: String = buffs[index].display_name
    buffs[index] = new_buff
    print("БАФ заменён: %s -> %s (множитель: x%.2f)" % [old_name, new_buff.display_name, get_buff_multiplier()])
    _close_replace_popup()

func _on_buff_rejected() -> void:
    print("БАФ отклонён: слоты остались прежними")
    _close_replace_popup()

func _close_replace_popup() -> void:
    if is_instance_valid(_replace_popup):
        _replace_popup.queue_free()
    _replace_popup = null

func take_damage(amount: float) -> void:
    hp -= amount
    print("Игрок получил урон:", amount, " HP:", hp)
    if hp <= 0:
        die()

func die() -> void:
    _close_replace_popup()
    buffs.clear()
    RunState.on_player_death()
    hp = max_hp
    print("Новый забег: HP восстановлен, бафы и добыча сгорели")