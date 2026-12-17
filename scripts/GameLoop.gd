extends Node

enum Phase { PREP, COMBAT, REWARD }

signal phase_changed(phase: Phase)

var phase: Phase = Phase.PREP:
    set(v):
        phase = v
        phase_changed.emit(v)

func enter_prep() -> void:
    phase = Phase.PREP

func enter_combat() -> void:
    phase = Phase.COMBAT

func enter_reward() -> void:
    phase = Phase.REWARD

func phase_name() -> String:
    match phase:
        Phase.PREP: return "PREP"
        Phase.COMBAT: return "COMBAT"
        Phase.REWARD: return "REWARD"
    return "?"

# Инвентарь (в т.ч. смена бафов) закрыт в бою — канон, Бой/Исполнение.
func is_inventory_open_allowed() -> bool:
    return phase != Phase.COMBAT