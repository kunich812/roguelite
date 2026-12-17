extends Node

enum Phase { PREP, COMBAT, REWARD }

signal phase_changed(phase: Phase)

var phase: Phase = Phase.PREP:
    set(v):
        phase = v
        phase_changed.emit(v)

func _ready() -> void:
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)
    _bind_key("move_up", KEY_W)
    _bind_key("move_down", KEY_S)
    _bind_key("start_combat", KEY_SPACE)
    _bind_key("debug_loot", KEY_L)
    _bind_mouse("shoot", MOUSE_BUTTON_LEFT)

func _bind_key(action: StringName, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    if InputMap.action_get_events(action).is_empty():
        var ev := InputEventKey.new()
        ev.physical_keycode = key
        InputMap.action_add_event(action, ev)

func _bind_mouse(action: StringName, button: MouseButton) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    if InputMap.action_get_events(action).is_empty():
        var ev := InputEventMouseButton.new()
        ev.button_index = button
        InputMap.action_add_event(action, ev)

func enter_prep() -> void: phase = Phase.PREP
func enter_combat() -> void: phase = Phase.COMBAT
func enter_reward() -> void: phase = Phase.REWARD

func phase_name() -> String:
    match phase:
        Phase.PREP: return "PREP"
        Phase.COMBAT: return "COMBAT"
        Phase.REWARD: return "REWARD"
    return "?"

# Канон: инвентарь ТОЛЬКО в безопасной зоне. PREP = safe-заглушка.
func is_inventory_open_allowed() -> bool:
    return phase == Phase.PREP