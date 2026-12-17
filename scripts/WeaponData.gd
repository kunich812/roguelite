class_name WeaponData
extends Resource

@export var display_name: String = "Стартовый пистолет"
@export var base_damage: float = 10.0
@export var attack_range: float = 600.0
# Кап: стенд-ин +30%. Канон-правило реляционное: потолок старта < лучшая добыча забега.
@export var max_meta_multiplier: float = 1.3
@export var meta_multiplier: float = 1.0

func effective_base_damage() -> float:
    var clamped := clampf(meta_multiplier, 1.0, max_meta_multiplier)
    return base_damage * clamped