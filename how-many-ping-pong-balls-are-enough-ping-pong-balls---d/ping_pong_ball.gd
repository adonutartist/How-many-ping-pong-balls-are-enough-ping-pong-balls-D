extends Area2D
var rotation_speed: float
@export var speed: float = 400.0
@export var lifetime: float = 4.0
var direction: Vector2 = Vector2.RIGHT
var life_timer: float = 0.0
var damage: int = 1
var enemy_ricochet: bool = false
var wall_ricochet: bool = false
var remaining_bounces: int = 0
var growing_amount: float = 0.0
var homing_turn_speed: float = 0.0

func _ready() -> void:
	rotation_speed = randf_range(-12.0, 12.0)
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)

func update_homing(delta: float) -> void:
	if homing_turn_speed <= 0.0:
		return
	var nearest_enemy: Node2D = null
	var nearest_distance: float = INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		if not enemy.has_method("take_damage"):
			continue
		var distance := global_position.distance_squared_to(
			enemy.global_position
		)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy
	if nearest_enemy == null:
		return
	var target_direction := (
		nearest_enemy.global_position - global_position
	).normalized()
	var current_angle := direction.angle()
	var target_angle := target_direction.angle()
	var new_angle := rotate_toward(
		current_angle,
		target_angle,
		homing_turn_speed * delta
	)
	direction = Vector2.RIGHT.rotated(new_angle).normalized()

func _physics_process(delta: float) -> void:
	update_homing(delta)
	var movement := direction * speed * delta
	if wall_ricochet and movement.length_squared() > 0.0:
		var query := PhysicsRayQueryParameters2D.create(
			global_position,
			global_position + movement,
			1
		)
		query.exclude = [get_rid()]
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			var wall_normal: Vector2 = hit["normal"]
			global_position = hit["position"] + wall_normal * 6.0
			direction = direction.bounce(wall_normal).normalized()
			_grow_after_bounce()
		else:
			global_position += movement
	else:
		global_position += movement
	rotation += rotation_speed * delta
	$Shadow.global_position = global_position + Vector2(2, 3)
	$Shadow.global_rotation = 0.0
	life_timer += delta
	if life_timer >= lifetime:
		queue_free()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()

func configure_upgrades(upgrades: Dictionary) -> void:
	var heavy_tier: int = upgrades.get("heavy_ball", 0)
	var speed_tier: int = upgrades.get("ball_speed", 0)
	var ricochet_tier: int = upgrades.get("enemy_bounce", 0)
	var extra_tier: int = upgrades.get("extra_bounces", 0)
	var growing_tier: int = upgrades.get("growing_ball", 0)
	var homing_tier: int = upgrades.get("heat_seeking", 0)
	damage = 1 + heavy_tier
	speed *= pow(1.15, speed_tier)
	enemy_ricochet = ricochet_tier > 0
	wall_ricochet = upgrades.get("wall_bounce", 0) > 0
	set_collision_mask_value(1, wall_ricochet)
	remaining_bounces = 1 + (extra_tier * 2) if enemy_ricochet else 0
	growing_amount = 0.18 + (0.04 * float(growing_tier - 1)) if growing_tier > 0 else 0.0
	homing_turn_speed = deg_to_rad(90.0 + (homing_tier - 1) * 45.0) if homing_tier > 0 else 0.0

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return
	body.take_damage(damage, global_position)
	if enemy_ricochet and remaining_bounces > 0:
		remaining_bounces -= 1
		var bounce_normal := global_position - body.global_position
		if bounce_normal.length_squared() == 0.0:
			bounce_normal = -direction
		bounce_normal = bounce_normal.normalized()
		direction = direction.bounce(bounce_normal).normalized()
		global_position += bounce_normal * 48.0
		_grow_after_bounce()
	else:
		queue_free()

func _grow_after_bounce() -> void:
	if growing_amount <= 0.0:
		return
	var new_scale := minf(scale.x * (1.0 + growing_amount), 4.0)
	scale = Vector2(new_scale, new_scale)
