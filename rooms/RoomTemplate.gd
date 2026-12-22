extends Node2D

func _ready() -> void:
    for child in get_children():
        if child is Marker2D and child.name.begins_with("EnemySpawn"):
            child.add_to_group("enemy_spawn")