extends Area2D

var speed: float = 600.0
var direction: Vector2
var damage: float = 10.0
var max_range: float = 600.0
var _traveled: float = 0.0

func _ready() -> void:
    z_index = 20
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    var step := direction * speed * delta
    position += step
    _traveled += step.length()
    if _traveled >= max_range:
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        return
    if body.has_method("take_damage"):
        body.take_damage(damage)
    queue_free()