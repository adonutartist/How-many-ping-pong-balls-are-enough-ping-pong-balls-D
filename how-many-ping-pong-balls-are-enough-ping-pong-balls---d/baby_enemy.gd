extends CharacterBody2D
@export var speed: float = 100.0
@export var max_health: int = 4
@export var knockback_strength: float = 180.0
@export var knockback_recovery: float = 700.0
var health: int
var target: Node2D
var hurt_timer: float = 0.0
var destination: Vector2
var decision_timer: float = 0.0
var waiting: bool = false
var wait_timer: float = 0.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow
const DONUT_DROP_SCENE = preload("res://DonutDrop.tscn")

func _ready() -> void:
	health = max_health
	collision_layer = 2
	collision_mask = 3
	add_to_group("enemies")
	add_to_group("baby_enemies")
	sprite.play("walk")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if hurt_timer > 0.0:
		hurt_timer -= delta
		velocity = velocity.move_toward(
			Vector2.ZERO,
			knockback_recovery * delta
		)
		move_and_slide()
		return
	if waiting:
		wait_timer -= delta
		velocity = Vector2.ZERO
		if wait_timer <= 0.0:
			waiting = false
			pick_destination()
		move_and_slide()
		return
	decision_timer -= delta
	if decision_timer <= 0.0:
		pick_destination()
	var offset := destination - global_position
	if offset.length() < 25.0:
		waiting = true
		wait_timer = randf_range(0.25, 0.8)
		velocity = Vector2.ZERO
	else:
		velocity = offset.normalized() * speed
		if absf(velocity.x) > 1.0:
			sprite.flip_h = velocity.x < 0.0
	move_and_slide()

func pick_destination() -> void:
	if not is_instance_valid(target):
		return
	decision_timer = randf_range(0.9, 2.2)
	var angle := randf_range(0.0, TAU)
	var distance := randf_range(100.0, 300.0)
	destination = target.global_position + Vector2.RIGHT.rotated(angle) * distance
	if target.velocity.length() > 30.0 and randf() < 0.45:
		var forward: Vector2 = target.velocity.normalized()
		var sideways: Vector2 = Vector2(-forward.y, forward.x)
		destination = (
			target.global_position
			+ forward * randf_range(100.0, 190.0)
			+ sideways * randf_range(-110.0, 110.0)
		)

func take_damage(amount: int, hit_position: Vector2) -> void:
	health -= amount
	var direction := (global_position - hit_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	velocity = direction * knockback_strength
	hurt_timer = 0.25
	sprite.play("hurt")
	if health <= 0:
		var death_position := global_position
		var donut = DONUT_DROP_SCENE.instantiate()
		get_parent().add_child(donut)
		donut.global_position = death_position
		if is_instance_valid(target) and target.has_method("spawn_split_balls"):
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
