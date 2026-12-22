extends Node
# Телеметрия темпа (канон: калибровка после вертикального среза, реальные минуты).
const SAVE := "user://calibration.save"
var _run_start := 0
var _combat_start := 0
var _segments: Array = []
var _runs: Array = []
var _label: Label

func _ready() -> void:
    _load()
    GameLoop.phase_changed.connect(_on_phase)
    RunState.run_reset.connect(_on_run_end)
    _build_hud()
    _report("СТАРТ")

func _now() -> int:
    return Time.get_ticks_msec()

func _on_phase(phase) -> void:
    if phase == GameLoop.Phase.COMBAT:
        if _run_start == 0:
            _run_start = _now()
        _combat_start = _now()
    elif _combat_start > 0:
        _segments.append((_now() - _combat_start) / 1000.0)
        _combat_start = 0

func _on_run_end() -> void:
    if _run_start == 0:
        return
    var total := (_now() - _run_start) / 1000.0
    _runs.append({"total_s": total, "segments": _segments.duplicate(), "rooms": _segments.size()})
    _save()
    print("КАЛИБРОВКА забег(смерть): всего=", snapped(total, 0.1), "с  боёв=", _segments.size(), "  сегменты(с)=", _segments)
    _run_start = 0
    _segments = []
    _report("ПОСЛЕ СМЕРТИ")

func _all_segments() -> Array:
    var all: Array = []
    for r in _runs:
        all.append_array(r["segments"])
    all.append_array(_segments)
    return all

func _avg_segment() -> float:
    var all := _all_segments()
    if all.is_empty():
        return 0.0
    var s := 0.0
    for v in all:
        s += v
    return s / all.size()

func _report(tag: String) -> void:
    print("КАЛИБРОВКА[", tag, "] забегов=", _runs.size(), "  средний бой/комнату=", snapped(_avg_segment(), 0.1), "с")

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 15
    add_child(layer)
    _label = Label.new()
    _label.position = Vector2(12, 120)
    _label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _label.add_theme_color_override("font_color", Color(0.6, 0.8, 0.9))
    layer.add_child(_label)

func _process(_d: float) -> void:
    var run_s := 0.0
    if _run_start > 0:
        run_s = (_now() - _run_start) / 1000.0
    var seg := 0.0
    if _combat_start > 0:
        seg = (_now() - _combat_start) / 1000.0
    _label.text = "КАЛИБРОВКА  забег=%.0fs  бой=%.0fs  средний бой/комнату=%.1fs  забегов=%d" % [run_s, seg, _avg_segment(), _runs.size()]

func _unhandled_input(e: InputEvent) -> void:
    if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_C:
        _report("РУЧНОЙ")

func _save() -> void:
    var f := FileAccess.open(SAVE, FileAccess.WRITE)
    if f:
        f.store_var(_runs)

func _load() -> void:
    if FileAccess.file_exists(SAVE):
        var f := FileAccess.open(SAVE_PATH_SAFE(), FileAccess.READ)
        if f:
            _runs = f.get_var()

func SAVE_PATH_SAFE() -> String:
    return SAVE