extends CharacterBody2D
@export var speed: float = 100.0
@export var max_health: int = 4
@export var knockback_strength: float = 180.0
@export var knockback_recovery: float = 700.0
var health: int
var target: Node2D
var target_manager: Node
var hurt_timer: float = 0.0
var destination: Vector2
var decision_timer: float = 0.0
var waiting: bool = false
var wait_timer: float = 0.0
var split_generation: int = 0
const MAX_SPLIT_GENERATION: int = 1
const BABY_SPLIT_SCALE: float = 0.65
@export var intercept_speed: float = 240.0
@export var bypass_speed: float = 320.0
@export var speed_change: float = 900.0
@export var obstacle_detection_distance: float = 145.0
@export var obstacle_detection_width: float = 65.0
@export var intercept_distance: float = 75.0
@export var prediction_time: float = 0.45
@export var separation_radius: float = 85.0
@export var separation_strength: float = 1.8
const DEATH_EFFECT_SCENE = preload("res://DeathEffect.tscn")
@export var steering_acceleration: float = 500.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow
const DONUT_DROP_SCENE = preload("res://DonutDrop.tscn")

func _ready() -> void:
	target_manager = get_tree().get_first_node_in_group("enemy_target_manager")
	health = max_health
	collision_layer = 2
	collision_mask = 3
	add_to_group("enemies")
	add_to_group("baby_enemies")
	sprite.play("walk")

func get_contact_radius() -> float:
	return 21.0 + 11.7 * global_scale.x

func split_into_babies() -> void:
	if split_generation >= MAX_SPLIT_GENERATION:
		return
	if not is_instance_valid(target):
		return
	var baby_scene: PackedScene = target.baby_enemy_scene
	if baby_scene == null:
		return
	var baby_count := randi_range(4, 8)
	for i in range(baby_count):
		var baby = baby_scene.instantiate()
		get_parent().add_child(baby)
		baby.global_position = global_position + Vector2.RIGHT.rotated(
			TAU * float(i) / float(baby_count)
		) * 35.0
		baby.scale = scale * BABY_SPLIT_SCALE
		baby.split_generation = split_generation + 1
		baby.set_target(target)
		var direction: Vector2 = (
			baby.global_position - global_position
		).normalized()
		baby.velocity = direction * randf_range(100.0, 180.0)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if hurt_timer > 0.0:
		hurt_timer -= delta
		velocity = velocity.move_toward(
			Vector2.ZERO,
			knockback_recovery * delta
		)
		if hurt_timer <= 0.0:
			sprite.play("walk")
		move_and_slide()
		return
	decision_timer -= delta
	if decision_timer <= 0.0:
		pick_destination()
	var desired_direction := (destination - global_position).normalized()
	var avoidance := Vector2.ZERO
	var crowd_blocked := false
	var left_crowd := 0
	var right_crowd := 0
	var nearby_enemies: Array = target_manager.get_nearby_enemies(global_position) if is_instance_valid(target_manager) else []
	for enemy in nearby_enemies:
		if enemy == self or not is_instance_valid(enemy):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		var distance := offset.length()
		if distance < 0.001:
			continue
		var forward_distance := offset.dot(desired_direction)
		var sideways_distance := absf(offset.cross(desired_direction))
		if forward_distance > 0.0 \
		and forward_distance < obstacle_detection_distance \
		and sideways_distance < obstacle_detection_width:
			crowd_blocked = true
			if offset.cross(desired_direction) > 0.0:
				left_crowd += 1
			else:
				right_crowd += 1
		if distance < separation_radius:
			avoidance -= offset.normalized() * (
				1.0 - distance / separation_radius
			)
	if crowd_blocked:
		var bypass_side := 1.0 if left_crowd < right_crowd else -1.0
		var bypass_direction := desired_direction.rotated(
			bypass_side * 0.9
		)
		desired_direction = (
			desired_direction * 0.35
			+ bypass_direction * 1.8
		)
	var steering := desired_direction + avoidance * separation_strength
	if steering.length_squared() > 0.001:
		steering = steering.normalized()
	var target_speed := intercept_speed
	if crowd_blocked:
		target_speed = bypass_speed
	velocity = velocity.move_toward(
		steering * target_speed,
		speed_change * delta
	)
	if absf(velocity.x) > 1.0:
		sprite.flip_h = velocity.x < 0.0
	move_and_slide()

func pick_destination() -> void:
	if not is_instance_valid(target):
		return
	decision_timer = 0.18
	var player_velocity: Vector2 = target.velocity
	var forward: Vector2
	if player_velocity.length() > 25.0:
		forward = player_velocity.normalized()
	else:
		forward = (target.global_position - global_position).normalized()
	if forward == Vector2.ZERO:
		forward = Vector2.RIGHT
	var sideways := Vector2(-forward.y, forward.x)
	var predicted_position := (
		target.global_position
		+ player_velocity * prediction_time
	)
	var side := signf(
		(global_position - target.global_position).dot(sideways)
	)
	if side == 0.0:
		side = 1.0
	destination = (
		predicted_position
		+ forward * intercept_distance
		+ sideways * side * 45.0
	)

func take_damage(
	amount: int,
	hit_position: Vector2,
	allow_ballplosion: bool = true
) -> void:
	health -= amount
	SoundManager.play_sfx("baby_hit")
	var direction := (global_position - hit_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	velocity = direction * knockback_strength
	hurt_timer = 0.25
	sprite.play("hurt")
	if health <= 0:
		SoundManager.play_sfx("baby_die")
		if is_instance_valid(target) and target.has_method("record_enemy_kill"):
			target.record_enemy_kill()
		var death_position := global_position
		var death_effect = DEATH_EFFECT_SCENE.instantiate()
		get_parent().add_child(death_effect)
		death_effect.global_position = death_position
		var effect_scale := randf_range(1.8, 2.4)
		if split_generation > 0:
			effect_scale *= 0.65
		death_effect.scale = scale * effect_scale
		split_into_babies()
		var donut = DONUT_DROP_SCENE.instantiate()
		get_parent().add_child(donut)
		donut.global_position = death_position
		if is_instance_valid(target):
			target.try_spawn_health_drop(death_position)
		if allow_ballplosion and is_instance_valid(target) and target.has_method("spawn_split_balls"):
			target.spawn_split_balls(death_position)
		queue_free()

func set_player_collision_enabled(enabled: bool) -> void:
	set_collision_mask_value(1, enabled)

func apply_knockback(direction: Vector2, strength: float) -> void:
	velocity = direction * strength
	hurt_timer = maxf(hurt_timer, 0.5)

func _process(_delta: float) -> void:
	shadow.animation = sprite.animation
	shadow.frame = sprite.frame
	shadow.frame_progress = sprite.frame_progress
	shadow.flip_h = sprite.flip_h

func set_target(player: Node2D) -> void:
	target = player
	pick_destination()
