extends Control

signal buff_replaced(new_buff: BuffData, replaced_index: int)
signal buff_rejected()

var _new_buff: BuffData
var _current_buffs: Array
var _btn_replace_0: Button
var _btn_replace_1: Button
var _btn_reject: Button

func setup(new_buff: BuffData, current_buffs: Array) -> void:
    _new_buff = new_buff
    _current_buffs = current_buffs

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    var panel := PanelContainer.new()
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    panel.custom_minimum_size = Vector2(500, 300)
    add_child(panel)
    
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 16)
    panel.add_child(vbox)
    
    var title := Label.new()
    title.text = "БАФОВ МАКСИМУМ (2/2)\nВыбери: заменить один или отказаться"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 20)
    vbox.add_child(title)
    
    var desc := Label.new()
    desc.text = "Новый баф: %s\n%s" % [_new_buff.display_name, _new_buff.description]
    desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc.add_theme_color_override("font_color", Color(0.7, 0.4, 1.0))
    vbox.add_child(desc)
    
    if _current_buffs.size() > 0:
        var buff0_text := "Заменить: %s" % _current_buffs[0].display_name
        _btn_replace_0 = Button.new()
        _btn_replace_0.text = buff0_text
        _btn_replace_0.custom_minimum_size = Vector2(400, 40)
        _btn_replace_0.pressed.connect(_on_replace_0)
        vbox.add_child(_btn_replace_0)
    
    if _current_buffs.size() > 1:
        var buff1_text := "Заменить: %s" % _current_buffs[1].display_name
        _btn_replace_1 = Button.new()
        _btn_replace_1.text = buff1_text
        _btn_replace_1.custom_minimum_size = Vector2(400, 40)
        _btn_replace_1.pressed.connect(_on_replace_1)
        vbox.add_child(_btn_replace_1)
    
    _btn_reject = Button.new()
    _btn_reject.text = "Отказаться"
    _btn_reject.custom_minimum_size = Vector2(400, 40)
    _btn_reject.pressed.connect(_on_reject)
    vbox.add_child(_btn_reject)

func _on_replace_0() -> void:
    buff_replaced.emit(_new_buff, 0)
    queue_free()

func _on_replace_1() -> void:
    buff_replaced.emit(_new_buff, 1)
    queue_free()

func _on_reject() -> void:
    buff_rejected.emit()
    queue_free()