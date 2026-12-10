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

func _ready() -> void:
	rotation_speed = randf_range(-12.0, 12.0)
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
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
	damage = 1 + heavy_tier
	speed *= pow(1.15, speed_tier)
	enemy_ricochet = ricochet_tier > 0
	wall_ricochet = upgrades.get("wall_bounce", 0) > 0
	set_collision_mask_value(1, wall_ricochet)
	remaining_bounces = 1 + (extra_tier * 2) if enemy_ricochet else 0
	growing_amount = 0.06 * growing_tier

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
		if enemy_ricochet and remaining_bounces > 0:
			remaining_bounces -= 1
			var bounce_normal := global_position - body.global_position
			if bounce_normal.length_squared() == 0.0:
				bounce_normal = -direction
			bounce_normal = bounce_normal.normalized()
			direction = direction.bounce(bounce_normal).normalized()
			global_position += bounce_normal * 48.0
			if growing_amount > 0.0:
				scale *= 1.0 + growing_amount
		else:
			queue_free()
	elif wall_ricochet:
		var left_distance: float = absf(global_position.x - (-1944.0))
		var right_distance: float = absf(global_position.x - 2175.0)
		var top_distance: float = absf(global_position.y - (-1138.0))
		var bottom_distance: float = absf(global_position.y - 1323.0)
		var closest_distance: float = minf(
			minf(left_distance, right_distance),
			minf(top_distance, bottom_distance)
		)
		if closest_distance == left_distance or closest_distance == right_distance:
			direction.x = -direction.x
		else:
			direction.y = -direction.y
