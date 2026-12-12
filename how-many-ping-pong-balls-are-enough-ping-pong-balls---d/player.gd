extends CharacterBody2D
@export var speed: float = 200.0
@export var dash_speed: float = 650.0
@export var dash_duration: float = 0.18
@export var afterimage_interval: float = 0.05
@export var afterimage_color: Color = Color(0.2, 0.9, 0.85, 0.65)
var is_dashing: bool = false
var survival_time: float = 0.0
var enemies_killed: int = 0
var times_touched: int = 0
var total_donuts_collected: int = 0
var death_screen_started: bool = false
const HEALTH_DROP_TEXTURE = preload("res://Health.png")
var health_drop_chance: float = 0.08
var knockback_velocity: Vector2 = Vector2.ZERO
@export var player_hit_knockback: float = 600.0
@export var knockback_friction: float = 1800.0
var hit_flash_tween: Tween
@export var baby_enemy_scene: PackedScene
@export var enemy_scene: PackedScene
@export var enemy_spawn_margin: float = 60.0
var wave_spawn_timer: float = 2.0
var upgrade_level: int = 0
@onready var player_shadow: AnimatedSprite2D = $AnimatedSprite2D/PlayerShadow
var dash_timer: float = 0.0
@export var dash_cooldown: float = 3.5
var dash_cooldown_timer: float = 0.0
var card_flip_animating: Array[bool] = []
var donuts_collected: int = 0
var pending_donuts: int = 0
var next_upgrade_cost: int = 5
var donut_text: Label
var dash_status_label: Label
var dash_reload_display: TextureRect
var dash_reload_frames: Array[AtlasTexture] = []
var dash_reload_frame_index: int = 0
var dash_reload_frame_timer: float = 0.0
var afterimage_timer: float = 0.0
var dash_direction: Vector2 = Vector2.RIGHT
var dash_animation: String = "idle"
@export var gun_distance: float = 40.0
@export var gun_height: float = -1.0
@export var gun_smoothing: float = 15.0
@onready var gun_pivot: Node2D = $GunPivot
@onready var gun: Sprite2D = $GunPivot/Gun
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shield_sprite: AnimatedSprite2D = $ShieldEffect
var is_dead: bool = false
@export var fire_interval: float = 0.2
@export var ping_pong_ball_scene: PackedScene
var fire_timer: float = 0.0
@onready var muzzle: Marker2D = $GunPivot/Gun/Muzzle
@export var max_ammo: int = 5
@export var reload_duration: float = 1.0
@export var reload_spin_speed: float = 12.0
var current_ammo: int = 5
@onready var health_bar: Control = $HUD/HealthBar
@onready var bar_background: ColorRect = $HUD/HealthBar/BarBackground
@onready var hp_fill: ColorRect = $HUD/HealthBar/HPFill
@onready var shield_fill: ColorRect = $HUD/HealthBar/ShieldFill
@onready var health_text: Label = $HUD/HealthBar/HealthText
var is_reloading: bool = false
var reload_timer: float = 0.0
@onready var gun_spin: Sprite2D = $GunPivot/GunSpin
@onready var dash_particles: GPUParticles2D = $DashParticles
@export var enemy_fast_scene: PackedScene
@export var max_health: int = 10
@export var max_shield: int = 5
@export var shield_duration: float = 5.0
@export var hits_to_activate_shield: int = 2
@export var shield_blast_radius: float = 150.0
@export var shield_knockback: float = 450.0
var current_health: int = 10
var current_shield: int = 0
var shield_active: bool = false
var shield_timer: float = 0.0
var health_hits_since_shield: int = 0
var contacting_enemies: Dictionary = {}
var level_up_active: bool = false
var level_up_ui: Control
var upgrade_gun_area: Control
var upgrade_cards: Array[Panel] = []
var upgrade_card_flipped: Array[bool] = []
var dragged_upgrade_card: Panel
var dragged_card_index: int = -1
var pause_active: bool = false
var tutorial_overlay: Control
var pause_button: TextureButton
var pause_overlay: Control
var pause_play_button: TextureButton
var pause_animation_timer: Timer
var pause_play_frames: Array[AtlasTexture] = []
var pause_play_frame_index: int = 0
var pause_restart_button: TextureButton
var pause_restart_frames: Array[AtlasTexture] = []
var pause_messages: Array[String] = [
	"why did you pause babe?",
	"the balls were on a roll...",
	"the enemies are getting suspicious.",
	"strategic timeout or panic timeout?",
	"the donuts aren't going to collect themselves.",
	"you paused the game, not the consequences.",
	"even chaos needs a little break.",
	"the arena is judging you.",
	"all that bouncing and now you need a break?",
	"the swarm misses you already.",
	" don't take a breath. the chaos can't wait.",
	"press play when you're done negotiating."
]
var drag_offset: Vector2 = Vector2.ZERO
var card_original_positions: Array[Vector2] = []
var card_pairs: Array[Dictionary] = [
	{
		"front": preload("res://CrushlingCardFront.png"),
		"back": preload("res://CrushlingCardBack.png")
	},
	{
		"front": preload("res://EpicCard.png"),
		"back": preload("res://EpicCard.png")
	},
	{
		"front": preload("res://LockedCard.png"),
		"back": preload("res://LockedCardBack.png")
	},
	{
		"front": preload("res://NutCard.png"),
		"back": preload("res://NutCardBack.png")
	},
	{
		"front": preload("res://PerkCard.png"),
		"back": preload("res://PerkCardBack.png")
	}
]
var epic_front := AtlasTexture.new()
var epic_back := AtlasTexture.new()
var upgrade_tiers: Dictionary = {}
var upgrade_definitions: Array[Dictionary] = [
	{"id": "max_health", "name": "Tuff Player", "description": "+2 maximum HP", "max_tier": 5},
	{"id": "max_ammo", "name": "Fat Magazine", "description": "+1 maximum ammo", "max_tier": 5},
	{"id": "reload_speed", "name": "No Reloads", "description": "10% faster reload", "max_tier": 5},
	{"id": "fire_rate", "name": "Rapid Fire", "description": "8% faster fire rate", "max_tier": 5},
	{"id": "enemy_bounce", "name": "Enemy Ricochet", "description": "Balls bounce off enemies", "max_tier": 1},
	{"id": "wall_bounce", "name": "Wall Ricochet", "description": "Balls bounce off arena walls", "max_tier": 1},
	{"id": "extra_bounces", "name": "Extra Bounces", "description": "+2 ball bounces", "max_tier": 5},
	{"id": "growing_ball", "name": "Fat Balls", "description": "Fatty balls after each bounce", "max_tier": 5},
	{"id": "split_enemy", "name": "Ballplosion", "description": "Enemies explode into more balls", "max_tier": 5},
	{"id": "heavy_ball", "name": "Spiky Ball", "description": "+1 ball damage", "max_tier": 5},
	{"id": "ball_speed", "name": "Flash Balls", "description": "+15% ball speed", "max_tier": 5},
	{"id": "heat_seeking", "name": "Homing Balls", "description": "Balls homes/curves toward nearby enemies", "max_tier": 5}
]

func get_available_upgrades() -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for upgrade in upgrade_definitions:
		var tier: int = upgrade_tiers.get(upgrade["id"], 0)
		if tier < upgrade["max_tier"]:
			var offer := upgrade.duplicate()
			offer["current_tier"] = tier
			offer["next_tier"] = tier + 1
			available.append(offer)
	return available

func _physics_process(delta: float) -> void:
	if is_dead or level_up_active:
		return
	if shield_active:
		shield_timer -= delta
		if shield_timer <= 0.0:
			end_shield()
	wave_spawn_timer -= delta
	if wave_spawn_timer <= 0.0:
		spawn_wave_enemy()
		spawn_chaos_burst()
		wave_spawn_timer = get_wave_spawn_interval()
	update_gun(delta)
	if is_reloading:
		reload_timer -= delta
		var spin_direction := 1.0 if gun.flip_v else -1.0
		gun_spin.rotation += reload_spin_speed * delta * spin_direction
		$GunPivot/GunSpinShadow.global_rotation = gun_spin.global_rotation
		$GunPivot/GunSpinShadow.global_position = gun_spin.global_position + Vector2(1.8, 3.6)
		if reload_timer <= 0.0:
			finish_reload()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not is_reloading:
		fire_timer -= delta
		if fire_timer <= 0.0:
			shoot()
			fire_timer = fire_interval
	else:
		fire_timer = 0.0
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	if Input.is_action_just_pressed("dash") and not is_dashing and dash_cooldown_timer <= 0.0:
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
			set_enemy_collisions(true)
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
	if not is_dashing:
		velocity += knockback_velocity
	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		knockback_friction * delta
	)
	move_and_slide()
	process_enemy_contacts()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	clear_run_enemies()
	velocity = Vector2.ZERO
	gun.visible = false
	gun_spin.visible = false
	$GunPivot/GunShadow.visible = false
	$GunPivot/GunSpinShadow.visible = false
	if is_instance_valid(pause_button):
		pause_button.visible = false
	sprite.play("death")

func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation == "death":
		sprite.pause()
		call_deferred("show_death_screen")

func start_dash(direction: Vector2) -> void:
	is_dashing = true
	dash_cooldown_timer = dash_cooldown
	set_enemy_collisions(false)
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
	ghost.add_to_group("afterimages")
	get_tree().current_scene.get_parent().add_child(ghost)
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
	ball.configure_upgrades(upgrade_tiers)
	get_tree().current_scene.get_parent().add_child(ball)
	ball.global_position = muzzle.global_position
	var shoot_direction := Vector2.RIGHT.rotated(
		gun_pivot.global_rotation
	)
	ball.set_direction(shoot_direction)
	SoundManager.play_sfx("shoot")
	current_ammo -= 1
	if current_ammo <= 0:
		start_reload()

func spawn_split_balls(death_position: Vector2) -> void:
	var tier: int = upgrade_tiers.get("split_enemy", 0)
	if tier <= 0 or ping_pong_ball_scene == null:
		return
	var ball_count: int = tier * 2
	var angle_offset := randf_range(0.0, TAU)
	for i in range(ball_count):
		var angle := angle_offset + TAU * float(i) / float(ball_count)
		var direction := Vector2.RIGHT.rotated(angle)
		var ball = ping_pong_ball_scene.instantiate()
		ball.triggers_ballplosion = false
		get_tree().current_scene.get_parent().add_child(ball)
		ball.global_position = death_position + direction * 30.0
		ball.configure_upgrades(upgrade_tiers)
		ball.set_direction(direction)

func start_reload() -> void:
	$GunPivot/GunShadow.visible = false
	$GunPivot/GunSpinShadow.visible = true
	is_reloading = true
	SoundManager.play_sfx("reload")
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
	if not is_dead and not get_tree().paused:
		survival_time += _delta
	player_shadow.animation = sprite.animation
	player_shadow.frame = sprite.frame
	player_shadow.frame_progress = sprite.frame_progress
	player_shadow.flip_h = sprite.flip_h
	update_dash_ui(_delta)

func get_wave_spawn_interval() -> float:
	if upgrade_level < 2:
		return 2.5
	elif upgrade_level < 4:
		return 2.0
	elif upgrade_level < 8:
		return 1.1
	elif upgrade_level < 13:
		return 0.65
	elif upgrade_level < 18:
		return 0.45
	elif upgrade_level < 25:
		return 0.32
	return 0.25

func spawn_wave_enemy() -> void:
	var enemy_count := 2
	var fast_chance := 0.0
	var baby_chance := 0.0
	var burst_chance := 0.0
	if upgrade_level >= 2:
		enemy_count = 3
		fast_chance = 5.0
		baby_chance = 0.0
		burst_chance = 0.0
	if upgrade_level >= 8:
		enemy_count = 5
		fast_chance = 25.0
		baby_chance = 20.0
		burst_chance = 25.0
	if upgrade_level >= 13:
		enemy_count = 10
		fast_chance = 35.0
		baby_chance = 45.0
		burst_chance = 50.0
	if upgrade_level >= 18:
		enemy_count = 12
		fast_chance = 35.0
		baby_chance = 55.0
		burst_chance = 60.0
	if upgrade_level >= 25:
		enemy_count = 15
		fast_chance = 35.0
		baby_chance = 60.0
		burst_chance = 70.0
	var enemy_cap := 100
	var current_count := get_tree().get_nodes_in_group("enemies").size()
	if current_count >= enemy_cap:
		return
	if randf() * 100.0 < burst_chance:
		enemy_count += randi_range(3, 6)
	enemy_count = mini(enemy_count, 18)
	for i in range(enemy_count):
		current_count = get_tree().get_nodes_in_group("enemies").size()
		if current_count >= enemy_cap:
			break
		var roll := randf() * 100.0
		if roll < baby_chance:
			spawn_baby_enemy()
		elif roll < baby_chance + fast_chance:
			spawn_fast_enemy()
		else:
			spawn_enemy()

func spawn_chaos_burst() -> void:
	if upgrade_level < 4:
		return
	var burst_chance := 20.0
	var burst_size := 5
	if upgrade_level >= 8:
		burst_chance = 25.0
		burst_size = 6
	if upgrade_level >= 13:
		burst_chance = 50.0
		burst_size = 9
	if upgrade_level >= 18:
		burst_chance = 60.0
		burst_size = 12
	if upgrade_level >= 25:
		burst_chance = 70.0
		burst_size = 14
	if randf() * 100.0 >= burst_chance:
		return
	for i in range(randi_range(3, burst_size)):
		if get_tree().get_nodes_in_group("enemies").size() >= 100:
			break
		var roll := randf()
		if roll < 0.15:
			spawn_enemy()
		elif roll < 0.55:
			spawn_fast_enemy()
		else:
			spawn_baby_enemy()

func spawn_enemy() -> void:
	if enemy_scene == null:
		return
	var enemy = enemy_scene.instantiate()
	get_tree().current_scene.get_parent().add_child(enemy)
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
	spawn_position = clamp_spawn_to_arena(spawn_position)
	enemy.global_position = spawn_position
	enemy.target = self

func _ready() -> void:
	SoundManager.play_music("GameTheme.ogg", -15.0)
	sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
	add_to_group("player")
	epic_front.atlas = preload("res://EpicCard.png")
	epic_front.region = Rect2(52, 0, 52, 68)
	epic_back.atlas = preload("res://EpicCard.png")
	epic_back.region = Rect2(0, 0, 52, 68)
	card_pairs[1]["front"] = epic_front
	card_pairs[1]["back"] = epic_back
	set_collision_mask_value(2, true)
	current_health = max_health
	current_shield = 0
	setup_health_ui()
	setup_pause_button()
	open_tutorial()
	update_health_ui()
	shield_sprite.animation_finished.connect(_on_shield_animation_finished)

func spawn_fast_enemy() -> void:
	if enemy_fast_scene == null:
		return
	var enemy = enemy_fast_scene.instantiate()
	get_tree().current_scene.get_parent().add_child(enemy)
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
	spawn_position = clamp_spawn_to_arena(spawn_position)
	enemy.global_position = spawn_position
	enemy.target = self

func set_enemy_collisions(enabled: bool) -> void:
	set_collision_mask_value(2, enabled)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("set_player_collision_enabled"):
			enemy.set_player_collision_enabled(enabled)

func take_player_damage(amount: int) -> void:
	if is_dead:
		return
	if shield_active:
		current_shield -= amount
		if current_shield <= 0:
			end_shield()
		else:
			update_health_ui()
		return
	SoundManager.play_sfx("player_hit")
	current_health -= amount
	health_hits_since_shield += 1
	if current_health > 0:
		play_player_hit_feedback()
	if current_health <= 0:
		current_health = 0
		update_health_ui()
		die()
		return
	if health_hits_since_shield >= hits_to_activate_shield:
		activate_shield()
	update_health_ui()

func activate_shield() -> void:
	shield_active = true
	SoundManager.play_sfx("shield")
	current_shield = max_shield
	shield_timer = shield_duration
	health_hits_since_shield = 0
	shield_sprite.visible = true
	shield_sprite.modulate.a = 1.0
	shield_sprite.play("shield")
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length() <= shield_blast_radius:
			var direction := Vector2.RIGHT
			if offset.length_squared() > 0.0:
				direction = offset.normalized()
			if enemy.has_method("apply_knockback"):
				enemy.apply_knockback(direction, shield_knockback)
	update_health_ui()

func end_shield() -> void:
	if not shield_active:
		return
	shield_active = false
	SoundManager.play_sfx("shield_break")
	current_shield = 0
	shield_timer = 0.0
	update_health_ui()
	blink_shield()

func blink_shield() -> void:
	for i in range(6):
		shield_sprite.visible = not shield_sprite.visible
		await get_tree().create_timer(0.12).timeout
	shield_sprite.visible = false

func process_enemy_contacts() -> void:
	if is_dashing:
		contacting_enemies.clear()
		return
	var current_contacts: Dictionary = {}
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var enemy := collision.get_collider()
		if not is_instance_valid(enemy):
			continue
		if not enemy.is_in_group("enemies"):
			continue
		var enemy_id: int = enemy.get_instance_id()
		current_contacts[enemy_id] = true
		if not contacting_enemies.has(enemy_id):
			times_touched += 1
			take_player_damage(1)
	contacting_enemies = current_contacts

func update_health_ui() -> void:
	var bar_width: float = bar_background.size.x
	var hp_ratio: float = clampf(
		float(current_health) / float(max_health),
		0.0,
		1.0
	)
	var hp_width: float = bar_width * hp_ratio
	var remaining_width: float = bar_width - hp_width
	var shield_width: float = 0.0
	if shield_active and max_health > 0:
		var shield_ratio: float = float(current_shield) / float(max_health)
		shield_width = minf(bar_width * shield_ratio, remaining_width)
	hp_fill.position = bar_background.position
	hp_fill.size = Vector2(hp_width, bar_background.size.y)
	shield_fill.position = Vector2(
		bar_background.position.x + hp_width,
		bar_background.position.y
	)
	shield_fill.size = Vector2(shield_width, bar_background.size.y)
	health_text.text = str(current_health) + "/" + str(max_health)

func setup_health_ui() -> void:
	$HUD/HealthBar/Border.offset_left = -3.0
	$HUD/HealthBar/Border.offset_top = -3.0
	$HUD/HealthBar/Border.offset_right = 3.0
	$HUD/HealthBar/Border.offset_bottom = 3.0
	bar_background.offset_left = 2.0
	bar_background.offset_top = 2.0
	bar_background.offset_right = 258.0
	bar_background.offset_bottom = 26.0
	bar_background.color = Color(0, 0, 0, 0.55)
	health_bar.anchor_left = 0.0
	health_bar.anchor_right = 0.0
	health_bar.anchor_top = 1.0
	health_bar.anchor_bottom = 1.0
	health_bar.offset_left = 25.0
	health_bar.offset_right = 285.0
	health_bar.offset_top = -65.0
	health_bar.offset_bottom = -37.0
	health_text.add_theme_color_override("font_shadow_color", Color.BLACK)
	health_text.add_theme_constant_override("shadow_offset_x", 2)
	health_text.add_theme_constant_override("shadow_offset_y", 2)
	health_text.add_theme_font_size_override("font_size", 24)
	donut_text = Label.new()
	$HUD.add_child(donut_text)
	donut_text.anchor_left = 1.0
	donut_text.anchor_right = 1.0
	donut_text.anchor_top = 1.0
	donut_text.anchor_bottom = 1.0
	donut_text.offset_left = -285.0
	donut_text.offset_right = -25.0
	donut_text.offset_top = -65.0
	donut_text.offset_bottom = -37.0
	donut_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	donut_text.add_theme_color_override("font_shadow_color", Color.BLACK)
	donut_text.add_theme_constant_override("shadow_offset_x", 2)
	donut_text.add_theme_constant_override("shadow_offset_y", 2)
	donut_text.add_theme_font_size_override("font_size", 24)
	update_donut_ui()
	dash_status_label = Label.new()
	$HUD.add_child(dash_status_label)
	dash_status_label.anchor_left = 1.0
	dash_status_label.anchor_right = 1.0
	dash_status_label.anchor_top = 0.0
	dash_status_label.anchor_bottom = 0.0
	dash_status_label.offset_left = -246.0
	dash_status_label.offset_right = -31.0
	dash_status_label.offset_top = 28.0
	dash_status_label.offset_bottom = 56.0
	dash_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dash_status_label.add_theme_font_size_override("font_size", 24)
	dash_status_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	dash_status_label.add_theme_constant_override("shadow_offset_x", 2)
	dash_status_label.add_theme_constant_override("shadow_offset_y", 2)
	var reload_texture := preload("res://ReloadDisplay.png")
	for row in range(3):
		for column in range(4):
			var frame := AtlasTexture.new()
			frame.atlas = reload_texture
			frame.region = Rect2(column * 8, row * 8, 8, 8)
			dash_reload_frames.append(frame)
	dash_reload_display = TextureRect.new()
	$HUD.add_child(dash_reload_display)
	dash_reload_display.anchor_left = 1.0
	dash_reload_display.anchor_right = 1.0
	dash_reload_display.anchor_top = 0.0
	dash_reload_display.anchor_bottom = 0.0
	dash_reload_display.offset_left = -65.0
	dash_reload_display.offset_right = -25.0
	dash_reload_display.offset_top = 19.0
	dash_reload_display.offset_bottom = 59.0
	dash_reload_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dash_reload_display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dash_reload_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dash_reload_display.visible = false

func _on_shield_animation_finished() -> void:
	if shield_sprite.animation == "shield" and shield_active:
		shield_sprite.pause()
		shield_sprite.frame = shield_sprite.sprite_frames.get_frame_count("shield") - 1

func update_dash_ui(_delta: float) -> void:
	if dash_cooldown_timer > 0.0:
		dash_status_label.text = "DASH READY IN"
		dash_reload_display.visible = true
		var cooldown_duration := maxf(dash_cooldown, 0.001)
		var elapsed := cooldown_duration - dash_cooldown_timer
		var progress := clampf(elapsed / cooldown_duration, 0.0, 1.0)
		var frame_index := mini(int(progress * 12.0), 11)
		dash_reload_display.texture = dash_reload_frames[frame_index]
	else:
		dash_status_label.text = "DASH READY"
		dash_reload_display.visible = false

func record_enemy_kill() -> void:
	enemies_killed += 1

func collect_donut(amount: int = 1) -> void:
	SoundManager.play_sfx("donut_pick")
	total_donuts_collected += amount
	pending_donuts += amount
	if not level_up_active:
		process_pending_donuts()

func process_pending_donuts() -> void:
	while pending_donuts > 0 and not level_up_active:
		pending_donuts -= 1
		donuts_collected += 1
		if donuts_collected >= next_upgrade_cost:
			donuts_collected -= next_upgrade_cost
			next_upgrade_cost += 3
			upgrade_level += 1
			update_donut_ui()
			open_level_up()
			return
	update_donut_ui()

func update_donut_ui() -> void:
	donut_text.text = str(donuts_collected) + "/" + str(next_upgrade_cost) + " Donuts"

func open_level_up() -> void:
	level_up_active = true
	pause_button.visible = false
	get_tree().paused = true
	level_up_ui = Control.new()
	level_up_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	level_up_ui.name = "LevelUpUI"
	level_up_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	level_up_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	$HUD.add_child(level_up_ui)
	var darkness := ColorRect.new()
	darkness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	darkness.color = Color(0, 0, 0, 0.8)
	darkness.mouse_filter = Control.MOUSE_FILTER_STOP
	level_up_ui.add_child(darkness)
	var gun_texture := AtlasTexture.new()
	gun_texture.atlas = load("res://GunsUI.png")
	gun_texture.region = Rect2(0, 32, 32, 32)
	var gun_display := TextureRect.new()
	gun_display.texture = gun_texture
	gun_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gun_display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gun_display.custom_minimum_size = Vector2(140, 140)
	gun_display.size = Vector2(140, 140)
	gun_display.position = Vector2(
		get_viewport_rect().size.x / 2.0 - 70,
		55
	)
	gun_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gun_shadow := TextureRect.new()
	gun_shadow.texture = gun_texture
	gun_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gun_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gun_shadow.size = gun_display.size
	gun_shadow.position = gun_display.position + Vector2(2.5, 5)
	gun_shadow.modulate = Color(0, 0, 0, 0.5882353)
	gun_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_shadow.z_index = -1
	level_up_ui.add_child(gun_shadow)
	level_up_ui.add_child(gun_display)
	upgrade_gun_area = Control.new()
	upgrade_gun_area.position = gun_display.position - Vector2(15, 15)
	upgrade_gun_area.size = Vector2(170, 170)
	upgrade_gun_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_up_ui.add_child(upgrade_gun_area)
	upgrade_cards.clear()
	upgrade_card_flipped.clear()
	card_flip_animating.clear()
	card_original_positions.clear()
	var viewport_width := get_viewport_rect().size.x
	var card_size := Vector2(170, 235)
	var card_gap := 45.0
	var total_width := card_size.x * 3.0 + card_gap * 2.0
	var start_x := (viewport_width - total_width) / 2.0
	var shuffled_card_pairs := card_pairs.duplicate()
	shuffled_card_pairs.shuffle()
	var shuffled_upgrades := get_available_upgrades()
	shuffled_upgrades.shuffle()
	for i in range(mini(3, shuffled_upgrades.size())):
		var card := Panel.new()
		card.name = "UpgradeCard" + str(i + 1)
		card.size = card_size
		card.position = Vector2(
			start_x + i * (card_size.x + card_gap),
			260
		)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var selected_pair: Dictionary = shuffled_card_pairs[i]
		var selected_upgrade: Dictionary = shuffled_upgrades[i]
		card.set_meta("upgrade_data", selected_upgrade)
		var card_art := TextureRect.new()
		card_art.texture = selected_pair["back"]
		card_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(card_art)
		card.set_meta("card_art", card_art)
		card.set_meta("card_front", selected_pair["front"])
		var upgrade_info := VBoxContainer.new()
		upgrade_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		upgrade_info.offset_left = 28
		upgrade_info.offset_top = 50
		upgrade_info.offset_right = -28
		upgrade_info.offset_bottom = -12
		upgrade_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		upgrade_info.visible = false
		var upgrade_name := Label.new()
		upgrade_name.text = selected_upgrade["name"]
		upgrade_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		upgrade_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		upgrade_name.add_theme_font_size_override("font_size", 17)
		upgrade_info.add_child(upgrade_name)
		var tier_label := Label.new()
		tier_label.text = "TIER " + str(selected_upgrade["next_tier"])
		tier_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tier_label.add_theme_font_size_override("font_size", 13)
		upgrade_info.add_child(tier_label)
		var description_label := Label.new()
		description_label.text = selected_upgrade["description"]
		description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		description_label.add_theme_font_size_override("font_size", 16)
		upgrade_info.add_child(description_label)
		card.add_child(upgrade_info)
		card.set_meta("upgrade_info", upgrade_info)
		card.gui_input.connect(_on_upgrade_card_input.bind(i))
		card.mouse_entered.connect(_on_upgrade_card_hover.bind(i))
		level_up_ui.add_child(card)
		upgrade_cards.append(card)
		upgrade_card_flipped.append(false)
		card_flip_animating.append(false)
		card_original_positions.append(card.position)
		card.pivot_offset = card.size / 2.0
		var instruction_label := Label.new()
		instruction_label.text = "Click on the cards to reveal them, then drag one to your gun to equip it.\nRemember: you can only choose one!"
		instruction_label.position = Vector2(0, 490)
		instruction_label.size = Vector2(viewport_width, 58)
		instruction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		instruction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		instruction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instruction_label.add_theme_color_override("font_color", Color.WHITE)
		instruction_label.add_theme_color_override("font_shadow_color", Color.BLACK)
		instruction_label.add_theme_constant_override("shadow_offset_x", 2)
		instruction_label.add_theme_constant_override("shadow_offset_y", 2)
		instruction_label.add_theme_font_size_override("font_size", 18)
		instruction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		level_up_ui.add_child(instruction_label)

func _on_upgrade_card_input(event: InputEvent, index: int) -> void:
	if not level_up_active or card_flip_animating[index]:
		return
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		if event.pressed:
			if not upgrade_card_flipped[index]:
				flip_upgrade_card(index)
			else:
				SoundManager.play_sfx("card_hover")
				dragged_upgrade_card = upgrade_cards[index]
				dragged_card_index = index
				drag_offset = dragged_upgrade_card.global_position - event.global_position
				dragged_upgrade_card.z_index = 10
		else:
			if dragged_upgrade_card != null:
				finish_upgrade_card_drag(event.global_position)
	elif event is InputEventMouseMotion:
		if dragged_upgrade_card != null:
			dragged_upgrade_card.global_position = event.global_position + drag_offset

func flip_upgrade_card(index: int) -> void:
	if card_flip_animating[index]:
		return
	card_flip_animating[index] = true
	upgrade_card_flipped[index] = true
	SoundManager.play_sfx("card_pick")
	var card := upgrade_cards[index]
	var card_art: TextureRect = card.get_meta("card_art")
	var card_shadow: TextureRect = card.get_meta("card_shadow")
	var tween := level_up_ui.create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(
		card,
		"scale:x",
		0.04,
		0.18
	).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		card_art.texture = card.get_meta("card_front")
		var info: VBoxContainer = card.get_meta("upgrade_info")
		info.visible = true
	)
	tween.tween_property(
		card,
		"scale:x",
		1.0,
		0.18
	).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		card_flip_animating[index] = false
	)

func finish_upgrade_card_drag(mouse_position: Vector2) -> void:
	var card := dragged_upgrade_card
	var index := dragged_card_index
	dragged_upgrade_card = null
	dragged_card_index = -1
	card.z_index = 0
	if upgrade_gun_area.get_global_rect().has_point(mouse_position):
		SoundManager.play_sfx("card_hover")
		choose_upgrade_card(index)
	else:
		card.position = card_original_positions[index]

func apply_upgrade(upgrade: Dictionary) -> void:
	var upgrade_id: String = upgrade["id"]
	var tier: int = upgrade["next_tier"]
	upgrade_tiers[upgrade_id] = tier
	match upgrade_id:
		"max_health":
			max_health += 2
			current_health += 2
			update_health_ui()
		"max_ammo":
			max_ammo += 1
			current_ammo += 1
		"reload_speed":
			reload_duration *= 0.9
		"fire_rate":
			fire_interval *= 0.92
	print("Applied upgrade: ", upgrade["name"], " Tier ", tier)

func choose_upgrade_card(index: int) -> void:
	var selected_upgrade: Dictionary = upgrade_cards[index].get_meta("upgrade_data")
	apply_upgrade(selected_upgrade)
	level_up_active = false
	level_up_ui.queue_free()
	level_up_ui = null
	upgrade_cards.clear()
	upgrade_card_flipped.clear()
	card_original_positions.clear()
	card_flip_animating.clear()
	dragged_upgrade_card = null
	upgrade_gun_area = null
	pause_button.visible = true
	get_tree().paused = false
	process_pending_donuts()

func spawn_baby_enemy() -> void:
	if baby_enemy_scene == null:
		return
	var baby_enemy_cap := 3
	if upgrade_level >= 4:
		baby_enemy_cap = 8
	if upgrade_level >= 8:
		baby_enemy_cap = 16
	if upgrade_level >= 13:
		baby_enemy_cap = 24
	if upgrade_level >= 18:
		baby_enemy_cap = 32
	if upgrade_level >= 25:
		baby_enemy_cap = 40
	if get_tree().get_nodes_in_group("baby_enemies").size() >= baby_enemy_cap:
		return
	var enemy = baby_enemy_scene.instantiate()
	get_tree().current_scene.get_parent().add_child(enemy)
	var viewport_size := get_viewport_rect().size
	var half_size: Vector2 = viewport_size / $Camera2D.zoom / 2.0
	var side := randi_range(0, 3)
	var spawn_position := global_position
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
	var padding := 100.0
	spawn_position.x = clampf(spawn_position.x, $Camera2D.limit_left + padding, $Camera2D.limit_right - padding)
	spawn_position.y = clampf(spawn_position.y, $Camera2D.limit_top + padding, $Camera2D.limit_bottom - padding)
	enemy.global_position = spawn_position
	enemy.set_target(self)

func clamp_spawn_to_arena(pos: Vector2) -> Vector2:
	var padding := 80.0
	pos.x = clampf(
		pos.x,
		$Camera2D.limit_left + padding,
		$Camera2D.limit_right - padding
	)
	pos.y = clampf(
		pos.y,
		$Camera2D.limit_top + padding,
		$Camera2D.limit_bottom - padding
	)
	return pos

func setup_pause_button() -> void:
	var pause_texture := load("res://pause.png") as Texture2D
	pause_button = TextureButton.new()
	pause_button.texture_normal = pause_texture
	pause_button.ignore_texture_size = true
	pause_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pause_button.size = Vector2(68, 68)
	pause_button.position = Vector2(16, 16)
	pause_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pause_button.pressed.connect(open_pause_menu)
	var shadow := TextureRect.new()
	shadow.texture = pause_texture
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shadow.size = pause_button.size
	shadow.position = pause_button.position + Vector2(2.5, 5)
	shadow.modulate = Color(0, 0, 0, 0.5882353)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.z_index = -1
	$HUD.add_child(shadow)
	$HUD.add_child(pause_button)
	var frame_one := AtlasTexture.new()
	frame_one.atlas = load("res://play.png")
	frame_one.region = Rect2(0, 0, 248, 120)
	var frame_two := AtlasTexture.new()
	frame_two.atlas = load("res://play.png")
	frame_two.region = Rect2(248, 0, 248, 120)
	pause_play_frames = [frame_one, frame_two]

func open_pause_menu() -> void:
	if is_dead or level_up_active or pause_active:
		return
	pause_active = true
	pause_button.visible = false
	get_tree().paused = true
	pause_overlay = Control.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$HUD.add_child(pause_overlay)
	var darkness := ColorRect.new()
	darkness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	darkness.color = Color(0, 0, 0, 0.8)
	darkness.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.add_child(darkness)
	var message := Label.new()
	message.text = pause_messages.pick_random()
	message.position = Vector2(30, get_viewport_rect().size.y / 2.0 - 85)
	message.size = Vector2(get_viewport_rect().size.x - 60, 55)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_color_override("font_color", Color.WHITE)
	message.add_theme_color_override("font_shadow_color", Color.BLACK)
	message.add_theme_constant_override("shadow_offset_x", 3)
	message.add_theme_constant_override("shadow_offset_y", 3)
	message.add_theme_font_size_override("font_size", 27)
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_overlay.add_child(message)
	var play_shadow := TextureRect.new()
	play_shadow.texture = pause_play_frames[0]
	play_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	play_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	play_shadow.size = Vector2(124, 60)
	play_shadow.position = Vector2(
		get_viewport_rect().size.x / 2.0 - 62 + 2.5,
		get_viewport_rect().size.y / 2.0 + 5
	)
	play_shadow.modulate = Color(0, 0, 0, 0.5882353)
	play_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_overlay.add_child(play_shadow)
	pause_play_button = TextureButton.new()
	pause_play_button.texture_normal = pause_play_frames[0]
	pause_play_button.ignore_texture_size = true
	pause_play_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pause_play_button.size = Vector2(124, 60)
	pause_play_button.position = Vector2(
		get_viewport_rect().size.x / 2.0 - 62,
		get_viewport_rect().size.y / 2.0
	)
	pause_play_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pause_play_button.pressed.connect(resume_game)
	pause_overlay.add_child(pause_play_button)
	_create_pause_restart_button(get_viewport_rect().size)
	pause_play_frame_index = 0
	pause_animation_timer = Timer.new()
	pause_animation_timer.wait_time = 0.35
	pause_animation_timer.one_shot = false
	pause_animation_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_animation_timer.timeout.connect(_animate_pause_play)
	pause_overlay.add_child(pause_animation_timer)
	pause_animation_timer.start()

func _animate_pause_play() -> void:
	pause_play_frame_index = 1 - pause_play_frame_index
	if is_instance_valid(pause_play_button):
		pause_play_button.texture_normal = pause_play_frames[pause_play_frame_index]
	if is_instance_valid(pause_restart_button):
		pause_restart_button.texture_normal = pause_restart_frames[pause_play_frame_index]

func resume_game() -> void:
	if not pause_active:
		return
	pause_active = false
	pause_overlay.queue_free()
	pause_overlay = null
	pause_play_button = null
	pause_animation_timer = null
	pause_button.visible = true
	get_tree().paused = false

func try_spawn_health_drop(drop_position: Vector2) -> void:
	if current_health >= max_health:
		return
	if randf() > health_drop_chance:
		return
	spawn_health_drop(drop_position)

func spawn_health_drop(drop_position: Vector2) -> void:
	var drop := Area2D.new()
	drop.set_script(preload("res://health_drop.gd"))
	var icon := Sprite2D.new()
	icon.name = "Sprite"
	icon.texture = HEALTH_DROP_TEXTURE
	drop.add_child(icon)
	var shadow := Sprite2D.new()
	shadow.name = "Shadow"
	shadow.texture = HEALTH_DROP_TEXTURE
	shadow.position = Vector2(1, 2)
	shadow.modulate = Color(0, 0, 0, 0.5882353)
	shadow.show_behind_parent = true
	drop.add_child(shadow)
	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 28.0
	collision.shape = circle
	drop.add_child(collision)
	get_tree().current_scene.get_parent().add_child(drop)
	var offset := Vector2.RIGHT.rotated(randf() * TAU) * 90.0
	drop.global_position = drop_position + offset

func clear_run_enemies() -> void:
	for group_name in [
		"enemies",
		"baby_enemies",
		"donut_drops",
		"health_drops",
		"death_effects",
		"projectiles",
        "afterimages"
	]:
		for object in get_tree().get_nodes_in_group(group_name):
			if is_instance_valid(object) and not object.is_queued_for_deletion():
				object.queue_free()

func play_player_hit_feedback() -> void:
	var closest_enemy: Node2D = null
	var closest_distance := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var distance := global_position.distance_squared_to(
			enemy.global_position
		)
		if distance < closest_distance:
			closest_distance = distance
			closest_enemy = enemy
	var knockback_direction := Vector2.ZERO
	if is_instance_valid(closest_enemy):
		knockback_direction = (
			global_position - closest_enemy.global_position
		).normalized()
	if knockback_direction == Vector2.ZERO:
		knockback_direction = -velocity.normalized()
	if knockback_direction == Vector2.ZERO:
		knockback_direction = Vector2.UP
	knockback_velocity = knockback_direction * player_hit_knockback
	if hit_flash_tween and hit_flash_tween.is_running():
		hit_flash_tween.kill()
	sprite.modulate = Color.WHITE
	hit_flash_tween = create_tween()
	for i in range(2):
		hit_flash_tween.tween_property(
			sprite, "modulate", Color(1.0, 0.2, 0.2), 0.09
		)
		hit_flash_tween.tween_property(
			sprite, "modulate", Color.WHITE, 0.09
		)

func open_tutorial() -> void:
	get_tree().paused = true
	tutorial_overlay = Control.new()
	tutorial_overlay.name = "TutorialOverlay"
	tutorial_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	tutorial_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tutorial_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$HUD.add_child(tutorial_overlay)
	var shadow_color := Color(0, 0, 0, 0.5882353)
	var shadow_offset := Vector2(2, 4)
	var darkness := ColorRect.new()
	darkness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	darkness.color = Color(0, 0, 0, 0.85)
	darkness.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_overlay.add_child(darkness)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_overlay.add_child(center)
	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(900, 440)
	content.add_theme_constant_override("separation", 35)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(content)
	var add_shadowed_label := func(parent: Control, label_text: String, font_size: int, color: Color = Color.WHITE) -> Label:
		var label := Label.new()
		label.text = label_text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", color)
		label.add_theme_color_override("font_shadow_color", shadow_color)
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 4)
		parent.add_child(label)
		return label
	var heading: Label = add_shadowed_label.call(content, "HOW TO PLAY", 42)
	heading.custom_minimum_size.y = 55
	var instructions := HBoxContainer.new()
	instructions.alignment = BoxContainer.ALIGNMENT_CENTER
	instructions.add_theme_constant_override("separation", 65)
	instructions.custom_minimum_size.y = 285
	content.add_child(instructions)
	var sheet := load("res://Sprite-0002.png") as Texture2D
	var wasd_atlas := AtlasTexture.new()
	wasd_atlas.atlas = sheet
	wasd_atlas.region = Rect2(0, 0, 72, 64)
	var roll_atlas := AtlasTexture.new()
	roll_atlas.atlas = sheet
	roll_atlas.region = Rect2(72, 0, 72, 64)
	var mouse_texture := load("res://mouse_left.png") as Texture2D
	var column_width := 210.0
	var image_height := 150.0
	var movement := VBoxContainer.new()
	movement.custom_minimum_size = Vector2(column_width, 250)
	movement.alignment = BoxContainer.ALIGNMENT_BEGIN
	movement.add_theme_constant_override("separation", 12)
	movement.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instructions.add_child(movement)
	var movement_image := TextureRect.new()
	movement_image.texture = wasd_atlas
	movement_image.custom_minimum_size = Vector2(column_width, image_height)
	movement_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	movement_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	movement_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movement.add_child(movement_image)
	var movement_label: Label = add_shadowed_label.call(movement, "WASD to move", 23)
	movement_label.custom_minimum_size.y = 38
	var rolling := VBoxContainer.new()
	rolling.custom_minimum_size = Vector2(column_width, 250)
	rolling.alignment = BoxContainer.ALIGNMENT_BEGIN
	rolling.add_theme_constant_override("separation", 12)
	rolling.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instructions.add_child(rolling)
	var roll_image := TextureRect.new()
	roll_image.texture = roll_atlas
	roll_image.custom_minimum_size = Vector2(column_width, image_height)
	roll_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	roll_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	roll_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rolling.add_child(roll_image)
	var roll_label: Label = add_shadowed_label.call(rolling, "SPACE to roll", 23)
	roll_label.custom_minimum_size.y = 38
	var roll_note: Label = add_shadowed_label.call(
		rolling,
		"Note: Rolling has i frames!\nDodge enemies with it.",
		16,
		Color(0.7, 0.85, 1.0)
	)
	roll_note.custom_minimum_size.y = 55
	var shooting := VBoxContainer.new()
	shooting.custom_minimum_size = Vector2(column_width, 250)
	shooting.alignment = BoxContainer.ALIGNMENT_BEGIN
	shooting.add_theme_constant_override("separation", 12)
	shooting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instructions.add_child(shooting)
	var mouse_image := TextureRect.new()
	mouse_image.texture = mouse_texture
	mouse_image.custom_minimum_size = Vector2(column_width, image_height)
	mouse_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mouse_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shooting.add_child(mouse_image)
	var shoot_label: Label = add_shadowed_label.call(shooting, "Left click to shoot", 21)
	shoot_label.custom_minimum_size.y = 38
	var shoot_note: Label = add_shadowed_label.call(
		shooting,
		"Hold left click to\nkeep shooting!",
		16,
		Color(0.7, 0.85, 1.0)
	)
	shoot_note.custom_minimum_size.y = 55
	var footer: Label = add_shadowed_label.call(
		content,
		"CLICK ANYWHERE TO BEGIN",
		19,
		Color(1.0, 0.85, 0.4)
	)
	footer.custom_minimum_size.y = 45
	tutorial_overlay.gui_input.connect(_on_tutorial_input)

func _on_tutorial_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			close_tutorial()

func close_tutorial() -> void:
	if not is_instance_valid(tutorial_overlay):
		return
	tutorial_overlay.queue_free()
	tutorial_overlay = null
	get_tree().paused = false

var death_overlay: Control
var death_message_label: Label
var survival_label: Label
var enemies_label: Label
var touches_label: Label
var donuts_label: Label
var final_message_label: Label
var retry_button: TextureButton
var retry_frames: Array[AtlasTexture] = []
var retry_frame_index: int = 0
var death_messages: Array[String] = [
	"my dog can do better than this xD",
	"go play some other game, son :p",
	"even the donuts survived longer than you ;-;",
	"the ghosts weren't even trying...",
	"that was certainly one of the attempts ever.",
	"skill issue detected. sending help...",
	"the nemos are celebrating your defeat.",
	"you had ONE job. just one.",
	"the ping pong balls send their condolences.",
	"perhaps walking into everything wasn't the plan?",
	"the arena has officially rejected you.",
	"well... at least you tried :D",
	"sorry babe you lost in my game :p just like you list in your life xD"
]

func _make_death_label(
	parent: Control,
	font_size: int,
	y_position: float
) -> Label:
	var label := Label.new()
	label.position = Vector2(20, y_position)
	label.size = Vector2(
		get_viewport_rect().size.x - 40,
		55
	)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 3)
	label.add_theme_constant_override("shadow_offset_y", 4)
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func show_death_screen() -> void:
	if death_screen_started:
		return
	death_screen_started = true
	SoundManager.play_sfx("highscore")
	get_tree().paused = true
	var screen := get_viewport_rect().size
	var center_y := screen.y * 0.5
	death_overlay = Control.new()
	death_overlay.name = "DeathScreen"
	death_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	death_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$HUD.add_child(death_overlay)
	var darkness := ColorRect.new()
	darkness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	darkness.color = Color(0, 0, 0, 0)
	darkness.mouse_filter = Control.MOUSE_FILTER_STOP
	death_overlay.add_child(darkness)
	var dark_tween := death_overlay.create_tween()
	dark_tween.tween_property(
		darkness,
		"color:a",
		0.86,
		0.8
	)
	await dark_tween.finished
	survival_label = _make_death_label(
		death_overlay,
		58,
		center_y - 115
	)
	survival_label.text = "00:00"
	var time_tween := death_overlay.create_tween()
	time_tween.tween_method(
		_update_survival_display,
		0.0,
		survival_time,
		maxf(survival_time * 0.01, 0.2)
	)
	await time_tween.finished
	death_message_label = _make_death_label(
		death_overlay,
		25,
		center_y - 185
	)
	await _type_death_text(
		death_message_label,
		death_messages.pick_random()
	)
	enemies_label = _make_death_label(
		death_overlay,
		25,
		center_y - 20
	)
	touches_label = _make_death_label(
		death_overlay,
		25,
		center_y + 30
	)
	donuts_label = _make_death_label(
		death_overlay,
		25,
		center_y + 80
	)
	await _count_death_score(
		enemies_label,
		"ENEMIES DEFEATED: ",
		enemies_killed
	)
	await _count_death_score(
		touches_label,
		"NEMO TOUCHES: ",
		times_touched
	)
	await _count_death_score(
		donuts_label,
		"DIABETIC DONUTS: ",
		total_donuts_collected
	)
	final_message_label = _make_death_label(
		death_overlay,
		21,
		center_y + 140
	)
	await _type_death_text(
		final_message_label,
		"take a screenshot and share your skill issue with other nemos in the comments section :D"
	)
	_create_death_retry_button(screen)

func _update_survival_display(value: float) -> void:
	var total_seconds := int(value)
	var minutes := total_seconds / 60
	var seconds := total_seconds % 60
	survival_label.text = "%02d:%02d" % [minutes, seconds]

func _count_death_score(
	label: Label,
	prefix: String,
	target_value: int
) -> void:
	label.text = prefix + "0"
	var tween := death_overlay.create_tween()
	tween.tween_method(
		_set_death_score.bind(label, prefix),
		0.0,
		float(target_value),
		0.85
	)
	await tween.finished

func _set_death_score(
	value: float,
	label: Label,
	prefix: String
) -> void:
	label.text = prefix + str(roundi(value))

func _type_death_text(label: Label, message: String) -> void:
	label.text = ""
	for i in range(message.length()):
		label.text += message[i]
		await get_tree().create_timer(0.035, true).timeout

func _create_death_retry_button(screen: Vector2) -> void:
	var texture := load("res://restart.png") as Texture2D
	var frame_width := texture.get_width() / 2.0
	var frame_height := float(texture.get_height())
	var frame_one := AtlasTexture.new()
	frame_one.atlas = texture
	frame_one.region = Rect2(0, 0, frame_width, frame_height)
	var frame_two := AtlasTexture.new()
	frame_two.atlas = texture
	frame_two.region = Rect2(frame_width, 0, frame_width, frame_height)
	retry_frames = [frame_one, frame_two]
	retry_button = TextureButton.new()
	retry_button.texture_normal = retry_frames[0]
	retry_button.ignore_texture_size = true
	retry_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	retry_button.size = Vector2(190, 95)
	retry_button.position = Vector2(
		screen.x * 0.5 - 95,
		screen.y * 0.5 + 195
	)
	retry_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	retry_button.pressed.connect(_retry_to_menu)
	death_overlay.add_child(retry_button)
	var animation_timer := Timer.new()
	animation_timer.wait_time = 0.22
	animation_timer.autostart = true
	animation_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	animation_timer.timeout.connect(_animate_retry_button)
	death_overlay.add_child(animation_timer)

func _animate_retry_button() -> void:
	retry_frame_index = 1 - retry_frame_index
	retry_button.texture_normal = retry_frames[retry_frame_index]

func _retry_to_menu() -> void:
	clear_run_enemies()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func _create_pause_restart_button(screen: Vector2) -> void:
	var texture := load("res://restart.png") as Texture2D
	var frame_width := texture.get_width() / 2.0
	var frame_height := float(texture.get_height())
	var frame_one := AtlasTexture.new()
	frame_one.atlas = texture
	frame_one.region = Rect2(0, 0, frame_width, frame_height)
	var frame_two := AtlasTexture.new()
	frame_two.atlas = texture
	frame_two.region = Rect2(frame_width, 0, frame_width, frame_height)
	pause_restart_frames = [frame_one, frame_two]
	var button_shadow := TextureRect.new()
	button_shadow.texture = frame_one
	button_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	button_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	button_shadow.size = Vector2(124, 60)
	button_shadow.position = Vector2(
		screen.x / 2.0 - 62 + 2.5,
		screen.y / 2.0 + 85 + 5
	)
	button_shadow.modulate = Color(0, 0, 0, 0.5882353)
	button_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_overlay.add_child(button_shadow)
	pause_restart_button = TextureButton.new()
	pause_restart_button.texture_normal = frame_one
	pause_restart_button.ignore_texture_size = true
	pause_restart_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pause_restart_button.size = Vector2(124, 60)
	pause_restart_button.position = Vector2(
		screen.x / 2.0 - 62,
		screen.y / 2.0 + 85
	)
	pause_restart_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pause_restart_button.pressed.connect(_end_run_from_pause)
	pause_overlay.add_child(pause_restart_button)

func _end_run_from_pause() -> void:
	if not pause_active or is_dead:
		return
	pause_active = false
	if is_instance_valid(pause_overlay):
		pause_overlay.queue_free()
	pause_overlay = null
	pause_play_button = null
	pause_restart_button = null
	pause_animation_timer = null
	get_tree().paused = false
	die()

func _on_upgrade_card_hover(index: int) -> void:
	if not level_up_active:
		return
	if index < 0 or index >= upgrade_card_flipped.size():
		return
	if not upgrade_card_flipped[index]:
		return
	SoundManager.play_sfx("card_hover")
