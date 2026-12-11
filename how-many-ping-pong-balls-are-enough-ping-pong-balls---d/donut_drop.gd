extends Area2D
@export var attraction_radius: float = 120.0
@export var attraction_acceleration: float = 1000.0
@export var max_attraction_speed: float = 650.0
@export var pickup_distance: float = 24.0
@export var merge_radius: float = 65.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow
var target_player: CharacterBody2D
var attraction_velocity: Vector2 = Vector2.ZERO
var donut_value: int = 1

func _ready() -> void:
	add_to_group("donut_drops")
	sprite.play("spin")
	shadow.play("spin")
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target_player = players[0] as CharacterBody2D
	call_deferred("merge_nearby_donuts")

func merge_nearby_donuts() -> void:
	for other in get_tree().get_nodes_in_group("donut_drops"):
		if other == self or not is_instance_valid(other):
			continue
		if other.is_queued_for_deletion():
			continue
		if global_position.distance_to(other.global_position) <= merge_radius:
			donut_value += other.donut_value
			other.queue_free()
	update_donut_appearance()

func update_donut_appearance() -> void:
	if donut_value >= 20:
		modulate = Color(1.0, 0.25, 0.25)
	elif donut_value >= 10:
		modulate = Color(0.75, 0.35, 1.0)
	elif donut_value >= 5:
		modulate = Color(1.0, 0.8, 0.2)
	else:
		modulate = Color.WHITE

func _process(_delta: float) -> void:
	shadow.frame = sprite.frame
	shadow.frame_progress = sprite.frame_progress

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target_player):
		return
	var distance := global_position.distance_to(target_player.global_position)
	if distance > attraction_radius:
		attraction_velocity = Vector2.ZERO
		return
	if distance <= pickup_distance:
		target_player.collect_donut(donut_value)
		queue_free()
		return
	var direction := (target_player.global_position - global_position).normalized()
	attraction_velocity = attraction_velocity.move_toward(
		direction * max_attraction_speed,
		attraction_acceleration * delta
	)
	global_position += attraction_velocity * delta
