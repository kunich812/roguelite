extends CharacterBody2D
var _dead := false
const PICKUP := preload("res://scenes/Pickup.tscn")

@export var speed: float = 100.0
@export var health: float = 50.0
@export var contact_damage: float = 10.0
@export var attack_interval: float = 0.8

var _cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	z_index = 20

func _physics_process(delta: float) -> void:
	if GameLoop.phase != GameLoop.Phase.COMBAT:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var to_player := player.global_position - global_position
	velocity = to_player.normalized() * speed
	move_and_slide()
	_cooldown -= delta
	if to_player.length() < 40.0 and _cooldown <= 0.0:
		_cooldown = attack_interval
		if player.has_method("take_damage"):
			player.take_damage(contact_damage)

func take_damage(amount: float) -> void:
	if _dead: return
	health -= amount
	print("Враг получил урон:", amount, " HP:", health)
	if health <= 0:
		die()

func die() -> void:
	if _dead: return
	_dead = true
	print("Враг уничтожен")
	var pk := PICKUP.instantiate()
	pk.global_position = global_position
	get_tree().current_scene.add_child.call_deferred(pk)
	RunState.add_meta(2)
	RunState.add_run_currency(5)
	queue_free()
