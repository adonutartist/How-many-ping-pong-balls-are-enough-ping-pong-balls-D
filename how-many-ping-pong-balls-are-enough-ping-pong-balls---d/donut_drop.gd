extends Area2D
@export var attraction_radius: float = 120.0
@export var attraction_acceleration: float = 1000.0
@export var max_attraction_speed: float = 650.0
@export var pickup_distance: float = 24.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow
var target_player: CharacterBody2D
var attraction_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	sprite.play("spin")
	shadow.play("spin")
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target_player = players[0] as CharacterBody2D

func _process(_delta: float) -> void:
	shadow.frame = sprite.frame
	shadow.frame_progress = sprite.frame_progress

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target_player):
		return
	var distance := global_position.distance_to(
		target_player.global_position
	)
	if distance > attraction_radius:
		attraction_velocity = Vector2.ZERO
		return
	if distance <= pickup_distance:
		target_player.collect_donut()
		queue_free()
		return
	var direction := (
		target_player.global_position - global_position
	).normalized()
	attraction_velocity = attraction_velocity.move_toward(
		direction * max_attraction_speed,
		attraction_acceleration * delta
	)
	global_position += attraction_velocity * delta
