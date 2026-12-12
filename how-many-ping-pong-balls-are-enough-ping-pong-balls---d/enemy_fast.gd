extends CharacterBody2D
@export var speed: float = 75.0
@export var max_health: int = 3
@export var knockback_strength: float = 180.0
@export var knockback_recovery: float = 700.0
@export var hurt_duration: float = 0.25
@export var stop_distance: float = 32.0
@export var hurt_speed_multiplier: float = 1.6
@export var hurt_animation_speed: float = 1.6
var health: int
var target: Node2D
var target_manager: Node
var hurt_timer: float = 0.0
const DEATH_EFFECT_SCENE = preload("res://DeathEffect.tscn")
var enraged: bool = false
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow
@export var avoidance_radius: float = 75.0
@export var avoidance_strength: float = 2.5
var shield_knockback_active: bool = false
var shield_saved_player_mask: bool = true
var shield_saved_enemy_mask: bool = true
const DONUT_DROP_SCENE = preload("res://DonutDrop.tscn")

func _ready() -> void:
	target_manager = get_tree().get_first_node_in_group("enemy_target_manager")
	health = max_health
	collision_layer = 2
	collision_mask = 3
	sprite.play("walk")

func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	if hurt_timer > 0.0:
		hurt_timer -= delta
		velocity = velocity.move_toward(
			Vector2.ZERO,
			knockback_recovery * delta
		)
		if hurt_timer <= 0.0:
			enraged = true
			sprite.speed_scale = hurt_animation_speed
			sprite.play("walk")
			if shield_knockback_active:
				shield_knockback_active = false
				set_collision_mask_value(1, shield_saved_player_mask)
				set_collision_mask_value(2, shield_saved_enemy_mask)
	else:
		var to_target := target.global_position - global_position
		var distance := to_target.length()
		if distance > stop_distance:
			var direction := to_target.normalized()
			var separation := Vector2.ZERO
			var nearby_enemies: Array = target_manager.get_nearby_enemies(global_position) if is_instance_valid(target_manager) else []
			for other in nearby_enemies:
				if other == self or not is_instance_valid(other):
					continue
				var offset: Vector2 = global_position - other.global_position
				var other_distance := offset.length()
				if other_distance > 0.0 and other_distance < avoidance_radius:
					var strength := (
						(avoidance_radius - other_distance)
						/ avoidance_radius
					)
					separation += offset.normalized() * strength
			var avoidance := separation.limit_length(1.0)
			direction = (
				direction + avoidance * avoidance_strength
			).normalized()
			var current_speed := speed
			if enraged:
				current_speed *= hurt_speed_multiplier
			velocity = direction * current_speed
			if direction.x != 0.0:
				sprite.flip_h = direction.x < 0.0
		else:
			velocity = Vector2.ZERO
	move_and_slide()

func take_damage(
	amount: int,
	hit_position: Vector2,
	allow_ballplosion: bool = true
) -> void:
	health -= amount
	SoundManager.play_sfx("cat_hit")
	var knockback_direction := (
		global_position - hit_position
	).normalized()
	velocity = knockback_direction * knockback_strength
	hurt_timer = hurt_duration
	sprite.speed_scale = 1.0
	sprite.play("hurt")
	if health <= 0:
		SoundManager.play_sfx("cat_death")
		if is_instance_valid(target) and target.has_method("record_enemy_kill"):
			target.record_enemy_kill()
		var death_position := global_position
		var death_effect = DEATH_EFFECT_SCENE.instantiate()
		get_parent().add_child(death_effect)
		death_effect.global_position = death_position
		var effect_scale := randf_range(1.8, 2.4)
		death_effect.scale = global_scale * effect_scale
		var drop_parent := get_parent()
		var donut = DONUT_DROP_SCENE.instantiate()
		drop_parent.add_child(donut)
		donut.global_position = death_position
		if is_instance_valid(target):
			target.try_spawn_health_drop(death_position)
		if allow_ballplosion and is_instance_valid(target) and target.has_method("spawn_split_balls"):
			target.spawn_split_balls(death_position)
		queue_free()

func set_player_collision_enabled(enabled: bool) -> void:
	if shield_knockback_active:
		shield_saved_player_mask = enabled
	else:
		set_collision_mask_value(1, enabled)

func apply_knockback(direction: Vector2, strength: float) -> void:
	shield_saved_player_mask = get_collision_mask_value(1)
	shield_saved_enemy_mask = get_collision_mask_value(2)
	shield_knockback_active = true
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, false)
	velocity = direction * strength
	hurt_timer = maxf(hurt_timer, 0.5)
	sprite.speed_scale = 1.0
	sprite.play("hurt")

func _process(_delta: float) -> void:
	shadow.animation = sprite.animation
	shadow.frame = sprite.frame
	shadow.frame_progress = sprite.frame_progress
	shadow.flip_h = sprite.flip_h
