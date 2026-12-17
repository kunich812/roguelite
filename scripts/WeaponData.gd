class_name WeaponData
extends Resource

@export var display_name: String = "Стартовый пистолет"
@export var base_damage: float = 10.0
# Кап мета-прокачки стартового оружия: сырой урон не выше +30% (канон, Прогрессия).
@export var max_meta_multiplier: float = 1.3

# Множитель от мета-прокачки. В бою/забеге не меняется.
@export var meta_multiplier: float = 1.0

func effective_base_damage() -> float:
    var clamped := clampf(meta_multiplier, 1.0, max_meta_multiplier)
    return base_damage * clamped