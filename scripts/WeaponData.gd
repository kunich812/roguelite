class_name WeaponData
extends Resource

@export var display_name: String = "Стартовый пистолет"
@export var base_damage: float = 10.0
@export var attack_range: float = 600.0
@export var max_meta_multiplier: float = 1.3
@export var meta_multiplier: float = 1.0

func effective_base_damage() -> float:
    return base_damage * clampf(meta_multiplier, 1.0, max_meta_multiplier)