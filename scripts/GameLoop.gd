extends Node

enum Phase { PREP, COMBAT, REWARD }

signal phase_changed(phase: Phase)

var phase: Phase = Phase.PREP:
    set(v):
        phase = v
        phase_changed.emit(v)

var _in_connector := false

func enter_prep() -> void:
    phase = Phase.PREP

func enter_combat() -> void:
    phase = Phase.COMBAT

func enter_reward() -> void:
    phase = Phase.REWARD

func enter_connector() -> void:
    _in_connector = true

func exit_connector() -> void:
    _in_connector = false

func phase_name() -> String:
    match phase:
        Phase.PREP: return "PREP"
        Phase.COMBAT: return "COMBAT"
        Phase.REWARD: return "REWARD"
    return "?"

func is_inventory_open_allowed() -> bool:
    if phase == Phase.COMBAT:
        return false
    return true  # PREP, REWARD и коннекторы (канон: коннекторы = безопасная зона)

func is_in_safe_zone() -> bool:
    return phase != Phase.COMBAT  # PREP, REWARD и коннекторы