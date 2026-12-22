extends Node
# Единственный источник экономики (канон: две валюты; забег горит, мета не горит).
signal run_reset
var run_loot: Array = []
var run_currency: int = 0
var meta_currency: int = 0
const SAVE_PATH := "user://meta.save"

var _reset_armed := false
var _armed_at := 0
var _reset_btn: Button

func _ready() -> void:
    _load_meta()
    print("МЕТА загружена с диска =", meta_currency)
    _build_debug_panel()

func add_run_loot(item_name: String) -> void:
    run_loot.append(item_name)

func add_run_currency(n: int) -> void:
    run_currency += n

func add_meta(n: int) -> void:
    meta_currency += n
    _save_meta()
    print("МЕТА: +", n, " осколков (всего=", meta_currency, ")")

func reset_meta() -> void:
    meta_currency = 0
    _save_meta()
    print("МЕТА СБРОШЕНА: 0 осколков, диск перезаписан")
    var cs := get_tree().current_scene
    if cs and cs.has_method("_refresh_hud"):
        cs.call("_refresh_hud")

func on_player_death() -> void:
    print("СМЕРТЬ: сгорело предметов=", run_loot.size(), " валюты забега=", run_currency, "; мета сохранена=", meta_currency)
    run_loot.clear()
    run_currency = 0
    run_reset.emit()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.physical_keycode == KEY_M:
            if event.shift_pressed:
                _request_reset()
            else:
                add_meta(10)

# --- DEBUG-панель: сброс меты. В релизе живёт только в мета-меню, не в бою. ---
func _build_debug_panel() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 20
    add_child(layer)
    _reset_btn = Button.new()
    _reset_btn.tooltip_text = "Двухшаговый сброс мета-валюты и диска. Shift+M — то же самое."
    _reset_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    _reset_btn.offset_left = -200.0
    _reset_btn.offset_top = 12.0
    _reset_btn.offset_right = -12.0
    _reset_btn.offset_bottom = 44.0
    _reset_btn.focus_mode = Control.FOCUS_NONE
    _reset_btn.pressed.connect(_request_reset)
    layer.add_child(_reset_btn)
    _refresh_reset_btn()

func _request_reset() -> void:
    if _reset_armed:
        _reset_armed = false
        reset_meta()
    else:
        _reset_armed = true
        _armed_at = Time.get_ticks_msec()
        get_tree().create_timer(3.0).timeout.connect(_disarm_reset)
    _refresh_reset_btn()

func _disarm_reset() -> void:
    if _reset_armed and Time.get_ticks_msec() - _armed_at >= 2900:
        _reset_armed = false
        _refresh_reset_btn()

func _refresh_reset_btn() -> void:
    if _reset_btn == null:
        return
    var sb := StyleBoxFlat.new()
    sb.set_corner_radius_all(4)
    sb.set_border_width_all(1)
    sb.content_margin_left = 10.0
    sb.content_margin_right = 10.0
    if _reset_armed:
        _reset_btn.text = "ТОЧНО? Жми ещё раз"
        sb.bg_color = Color(0.45, 0.08, 0.08, 0.95)
        sb.border_color = Color(1.0, 0.35, 0.3)
        _reset_btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.82))
    else:
        _reset_btn.text = "DEBUG: сброс меты"
        sb.bg_color = Color(0.09, 0.10, 0.12, 0.92)
        sb.border_color = Color(0.9, 0.45, 0.25)
        _reset_btn.add_theme_color_override("font_color", Color(0.95, 0.8, 0.6))
    _reset_btn.add_theme_stylebox_override("normal", sb)
    var hover := sb.duplicate() as StyleBoxFlat
    hover.bg_color = sb.bg_color.lightened(0.12)
    _reset_btn.add_theme_stylebox_override("hover", hover)
    var pressed := sb.duplicate() as StyleBoxFlat
    pressed.bg_color = sb.bg_color.darkened(0.15)
    _reset_btn.add_theme_stylebox_override("pressed", pressed)

func _save_meta() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_var(meta_currency)

func _load_meta() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if f:
            meta_currency = f.get_var()