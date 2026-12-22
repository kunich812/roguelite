extends Control

signal buff_replaced(new_buff: BuffData, replaced_index: int)
signal buff_rejected()

var _new_buff: BuffData
var _current_buffs: Array[BuffData]

func setup(new_buff: BuffData, current_buffs: Array[BuffData]) -> void:
    _new_buff = new_buff
    _current_buffs = current_buffs

func _ready() -> void:
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.6)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(dim)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.custom_minimum_size = Vector2(520, 0)
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(panel)
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 12)
    panel.add_child(vbox)
    var title := Label.new()
    title.text = "БАФОВ МАКСИМУМ (2/2): заменить или отказаться?"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 20)
    vbox.add_child(title)
    var desc := Label.new()
    desc.text = "Новый: %s — %s" % [_new_buff.display_name, _new_buff.description]
    desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc.add_theme_color_override("font_color", Color(0.75, 0.45, 1.0))
    vbox.add_child(desc)
    for i in range(_current_buffs.size()):
        var b := _current_buffs[i]
        var btn := Button.new()
        btn.text = "Заменить слот %d: %s (x%.2f)" % [i + 1, b.display_name, b.damage_multiplier]
        btn.custom_minimum_size = Vector2(460, 40)
        btn.pressed.connect(_on_replace.bind(i))
        vbox.add_child(btn)
    var reject := Button.new()
    reject.text = "Отказаться"
    reject.custom_minimum_size = Vector2(460, 40)
    reject.pressed.connect(_on_reject)
    vbox.add_child(reject)

func _on_replace(index: int) -> void:
    buff_replaced.emit(_new_buff, index)
    queue_free()

func _on_reject() -> void:
    buff_rejected.emit()
    queue_free()