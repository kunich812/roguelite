extends Area2D

var loot_name: String = "добыча с врага"
var currency: int = 5

func _ready() -> void:
    add_to_group("pickup")
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        RunState.add_run_loot(loot_name)
        RunState.add_run_currency(currency)
        print("Подобрано:", loot_name, " +", currency, " валюты забега")
        queue_free()