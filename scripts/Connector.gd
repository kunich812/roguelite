extends Node2D

func _ready() -> void:
    var area := Area2D.new()
    area.name = "SafeZoneTrigger"
    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(200, 400)
    col.shape = shape
    area.add_child(col)
    add_child(area)
    area.body_entered.connect(_on_body_entered)
    area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        GameLoop.enter_connector()
        print(">>> КОННЕКТОР <<< инвентарь открыт (безопасная зона)")

func _on_body_exited(body: Node2D) -> void:
    if body.is_in_group("player"):
        GameLoop.exit_connector()
        print(">>> ВЫХОД ИЗ КОННЕКТОРА <<<")