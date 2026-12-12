extends Area2D
@export var attraction_radius: float = 120.0
@export var attraction_acceleration: float = 1000.0
@export var max_attraction_speed: float = 650.0
@export var pickup_distance: float = 24.0
var target_player: CharacterBody2D
var attraction_velocity: Vector2 = Vector2.ZERO
@onready var sprite: Sprite2D = $Sprite
@onready var shadow: Sprite2D = $Shadow

func _ready() -> void:
	add_to_group("health_drops")
	scale = Vector2(2.5, 2.5)
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target_player = players[0] as CharacterBody2D
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target_player):
		return
	var distance := global_position.distance_to(target_player.global_position)
	if distance > attraction_radius:
		attraction_velocity = Vector2.ZERO
		return
	if distance <= pickup_distance:
		collect_health()
		return
	var direction := (target_player.global_position - global_position).normalized()
	attraction_velocity = attraction_velocity.move_toward(
		direction * max_attraction_speed,
		attraction_acceleration * delta
	)
	global_position += attraction_velocity * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collect_health()

func collect_health() -> void:
	if not is_instance_valid(target_player):
		queue_free()
		return
	if target_player.current_health < target_player.max_health:
		target_player.current_health = mini(
			target_player.current_health + 1,
			target_player.max_health
		)
		target_player.update_health_ui()
	queue_free()
