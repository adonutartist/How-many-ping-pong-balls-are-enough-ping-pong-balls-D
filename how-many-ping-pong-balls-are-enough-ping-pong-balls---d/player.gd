extends CharacterBody2D
@export var speed: float = 200.0
@export var dash_speed: float = 650.0
@export var dash_duration: float = 0.18
@export var afterimage_interval: float = 0.05
@export var afterimage_color: Color = Color(0.2, 0.9, 0.85, 0.65)
var is_dashing: bool = false
@export var enemy_scene: PackedScene
@export var enemy_spawn_interval: float = 3.0
@export var enemy_spawn_margin: float = 60.0
var enemy_spawn_timer: float = 2.0
@onready var player_shadow: AnimatedSprite2D = $AnimatedSprite2D/PlayerShadow
var dash_timer: float = 0.0
var afterimage_timer: float = 0.0
var dash_direction: Vector2 = Vector2.RIGHT
var dash_animation: String = "idle"
@export var gun_distance: float = 40.0
@export var gun_height: float = -1.0
@export var gun_smoothing: float = 15.0
@onready var gun_pivot: Node2D = $GunPivot
@onready var gun: Sprite2D = $GunPivot/Gun
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var is_dead: bool = false
@export var fire_interval: float = 0.2
@export var ping_pong_ball_scene: PackedScene
var fire_timer: float = 0.0
@onready var muzzle: Marker2D = $GunPivot/Gun/Muzzle
@export var max_ammo: int = 5
@export var reload_duration: float = 1.0
@export var reload_spin_speed: float = 12.0
var current_ammo: int = 5
var is_reloading: bool = false
var reload_timer: float = 0.0
@onready var gun_spin: Sprite2D = $GunPivot/GunSpin
@onready var dash_particles: GPUParticles2D = $DashParticles
@export var enemy_fast_scene: PackedScene
@export var enemy_fast_spawn_interval: float = 7.0
var enemy_fast_spawn_timer: float = 4.0

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	enemy_spawn_timer -= delta
	if enemy_spawn_timer <= 0.0:
		spawn_enemy()
		enemy_spawn_timer = enemy_spawn_interval
	enemy_fast_spawn_timer -= delta
	if enemy_fast_spawn_timer <= 0.0:
		spawn_fast_enemy()
		enemy_fast_spawn_timer = enemy_fast_spawn_interval
	update_gun(delta)
	if is_reloading:
		reload_timer -= delta
		var spin_direction := 1.0 if gun.flip_v else -1.0
		gun_spin.rotation += reload_spin_speed * delta * spin_direction
		$GunPivot/GunSpinShadow.global_rotation = gun_spin.global_rotation
		$GunPivot/GunSpinShadow.global_position = gun_spin.global_position + Vector2(1.8, 3.6)
		if reload_timer <= 0.0:
			finish_reload()
	else:
		fire_timer -= delta
		if fire_timer <= 0.0:
			shoot()
			fire_timer = fire_interval
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)
	if Input.is_action_just_pressed("dash") and not is_dashing:
		start_dash(direction)
	if is_dashing:
		dash_timer -= delta
		afterimage_timer -= delta
		velocity = dash_direction * dash_speed
		if afterimage_timer <= 0:
			create_afterimage()
			afterimage_timer = afterimage_interval
		if dash_timer <= 0:
			is_dashing = false
			dash_particles.emitting = false
	else:
		velocity = direction * speed
		if direction.x < 0:
			sprite.flip_h = true
		elif direction.x > 0:
			sprite.flip_h = false
		if direction != Vector2.ZERO:
			sprite.play("walk")
		else:
			sprite.play("idle")
	move_and_slide()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	sprite.play("death")

func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation == "death":
		sprite.pause()

func start_dash(direction: Vector2) -> void:
	is_dashing = true
	dash_particles.emitting = true
	dash_timer = dash_duration
	afterimage_timer = 0.0
	if direction != Vector2.ZERO:
		dash_direction = direction.normalized()
		dash_animation = "walk"
		if direction.x < 0:
			sprite.flip_h = true
		elif direction.x > 0:
			sprite.flip_h = false
	else:
		dash_direction = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
		dash_animation = "idle"
	sprite.play(dash_animation)
	var opposite_direction := -dash_direction.normalized()
	var particle_material := dash_particles.process_material as ParticleProcessMaterial
	particle_material.direction = Vector3(
		opposite_direction.x,
		opposite_direction.y,
		0.0
	)

func create_afterimage() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(
		dash_animation,
		sprite.frame
	)
	ghost.flip_h = sprite.flip_h
	ghost.centered = sprite.centered
	ghost.offset = sprite.offset
	ghost.global_position = sprite.global_position
	ghost.global_rotation = sprite.global_rotation
	ghost.global_scale = sprite.global_scale
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.modulate = afterimage_color
	ghost.z_index = sprite.z_index - 1
	get_parent().add_child(ghost)
	var tween := create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.3)
	tween.tween_callback(ghost.queue_free)

func update_gun(delta: float) -> void:
	var mouse_position := get_global_mouse_position()
	var direction := mouse_position - global_position
	var target_angle := direction.angle()
	sprite.flip_h = direction.x < 0
	var orbit_radius := 40.0
	var orbit_offset := Vector2.RIGHT.rotated(target_angle) * orbit_radius
	gun_pivot.position = orbit_offset
	gun_pivot.rotation = lerp_angle(
		gun_pivot.rotation,
		target_angle,
		12.0 * delta
	)
	$GunPivot/GunShadow.global_rotation = gun.global_rotation
	$GunPivot/GunShadow.flip_v = gun.flip_v
	gun.flip_v = abs(target_angle) > PI / 2
	$GunPivot/GunShadow.flip_v = gun.flip_v
	$GunPivot/GunShadow.global_position = gun.global_position + Vector2(2.5, 5)

func shoot() -> void:
	if ping_pong_ball_scene == null:
		return
	if current_ammo <= 0:
		start_reload()
		return
	var ball = ping_pong_ball_scene.instantiate()
	get_parent().add_child(ball)
	ball.global_position = muzzle.global_position
	var shoot_direction := Vector2.RIGHT.rotated(
		gun_pivot.global_rotation
	)
	ball.set_direction(shoot_direction)
	current_ammo -= 1
	if current_ammo <= 0:
		start_reload()

func start_reload() -> void:
	$GunPivot/GunShadow.visible = false
	$GunPivot/GunSpinShadow.visible = true
	is_reloading = true
	reload_timer = reload_duration
	gun.visible = false
	gun_spin.visible = true
	gun_spin.rotation = 0.0

func finish_reload() -> void:
	$GunPivot/GunShadow.visible = true
	$GunPivot/GunSpinShadow.visible = false
	is_reloading = false
	current_ammo = max_ammo
	gun_spin.visible = false
	gun.visible = true
	gun_spin.rotation = 0.0
	fire_timer = 0.0

func _process(_delta: float) -> void:
	player_shadow.animation = sprite.animation
	player_shadow.frame = sprite.frame
	player_shadow.frame_progress = sprite.frame_progress
	player_shadow.flip_h = sprite.flip_h

func spawn_enemy() -> void:
	if enemy_scene == null:
		return
	var enemy = enemy_scene.instantiate()
	get_parent().add_child(enemy)
	var viewport_size := get_viewport_rect().size
	var camera_zoom: Vector2 = $Camera2D.zoom
	var half_size: Vector2 = viewport_size / camera_zoom / 2.0
	var side := randi_range(0, 3)
	var spawn_position := global_position
	match side:
		0: #topp
			spawn_position += Vector2(
				randf_range(-half_size.x, half_size.x),
				-half_size.y - enemy_spawn_margin
			)
		1: #Botton
			spawn_position += Vector2(
				randf_range(-half_size.x, half_size.x),
				half_size.y + enemy_spawn_margin
			)
		2: #Left
			spawn_position += Vector2(
				-half_size.x - enemy_spawn_margin,
				randf_range(-half_size.y, half_size.y)
			)
		3: #Right
			spawn_position += Vector2(
				half_size.x + enemy_spawn_margin,
				randf_range(-half_size.y, half_size.y)
			)
	enemy.global_position = spawn_position
	enemy.target = self

func _ready() -> void:
	set_collision_mask_value(2, true)


func spawn_fast_enemy() -> void:
	if enemy_fast_scene == null:
		return
	var enemy = enemy_fast_scene.instantiate()
	get_parent().add_child(enemy)
	var viewport_size: Vector2 = get_viewport_rect().size
	var camera_zoom: Vector2 = $Camera2D.zoom
	var half_size: Vector2 = viewport_size / camera_zoom / 2.0
	var spawn_position := global_position
	var side := randi_range(0, 3)
	match side:
		0:
			spawn_position += Vector2(
				randf_range(-half_size.x, half_size.x),
				-half_size.y - enemy_spawn_margin
			)
		1:
			spawn_position += Vector2(
				randf_range(-half_size.x, half_size.x),
				half_size.y + enemy_spawn_margin
			)
		2:
			spawn_position += Vector2(
				-half_size.x - enemy_spawn_margin,
				randf_range(-half_size.y, half_size.y)
			)
		3:
			spawn_position += Vector2(
				half_size.x + enemy_spawn_margin,
				randf_range(-half_size.y, half_size.y)
			)
	enemy.global_position = spawn_position
	enemy.target = self
