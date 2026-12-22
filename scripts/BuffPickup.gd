extends Area2D

var buff: BuffData

func _ready() -> void:
    add_to_group("buff_pickup")
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player") and body.has_method("try_add_buff"):
        body.try_add_buff(buff)
        queue_free()