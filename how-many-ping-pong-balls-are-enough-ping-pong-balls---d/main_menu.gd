extends Node2D
const PLAYER_SCENE: PackedScene = preload("res://Player.tscn")
const GHOST_SCENE: PackedScene = preload("res://Enemy.tscn")
const BABY_SCENE: PackedScene = preload("res://BabyEnemy.tscn")
var play_button: AnimatedSprite2D
var player_display: AnimatedSprite2D
var baby_display: CharacterBody2D
const BALL_SCENE: PackedScene = preload("res://PingPongBall.tscn")
var menu_balls: Array[Dictionary] = []
var menu_collision_targets: Array[Node2D] = []
var ball_spawn_timer: float = 2.0
var campfire_display: AnimatedSprite2D
var ghost_display: AnimatedSprite2D
var title_display: AnimatedSprite2D
var nemo_display: Sprite2D

func _ready() -> void:
	var screen: Vector2 = get_viewport_rect().size
	_create_background(screen)
	_create_campfire(screen)
	_create_characters(screen)
	_create_menu_art(screen)
	randomize()
	ball_spawn_timer = randf_range(2.0, 5.0)

func _create_background(screen: Vector2) -> void:
	var source: Node = PLAYER_SCENE.instantiate()
	source.set_script(null)
	var ground: TileMapLayer = source.get_node("World/Ground").duplicate() as TileMapLayer
	source.free()
	var background: Node2D = Node2D.new()
	background.name = "MenuBackground"
	background.position = Vector2(screen.x * 0.75, screen.y * 0.5)
	background.scale = Vector2(1, 1)
	background.z_index = -10
	add_child(background)
	ground.modulate = Color(0.71, 0.876, 0.968, 1.0)
	ground.position = Vector2.ZERO
	background.add_child(ground)

func _make_animation(
	texture_path: String,
	frame_count: int,
	fps: float,
	max_width: float,
	max_height: float
) -> AnimatedSprite2D:
	var texture: Texture2D = load(texture_path) as Texture2D
	var frame_width: float = float(texture.get_width()) / float(frame_count)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("default")
	frames.set_animation_loop("default", true)
	frames.set_animation_speed("default", fps)
	for i in range(frame_count):
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(
			float(i) * frame_width,
			0,
			frame_width,
			float(texture.get_height())
		)
		frames.add_frame("default", atlas)
	var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.animation = "default"
	sprite.play()
	var fit: float = minf(
		max_width / frame_width,
		max_height / float(texture.get_height())
	)
	sprite.scale = Vector2.ONE * fit
	return sprite

func _make_camp_animation() -> AnimatedSprite2D:
	var texture: Texture2D = load("res://Camp.png") as Texture2D
	var frame_width: float = texture.get_width() / 2.0
	var frame_height: float = texture.get_height() / 2.0
	var frames := SpriteFrames.new()
	frames.add_animation("default")
	frames.set_animation_loop("default", true)
	frames.set_animation_speed("default", 9.0)
	var durations: Array[float] = [1.0, 1.0, 1.0, 1.0]
	for i in range(4):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(
			(i % 2) * frame_width,
			(i / 2) * frame_height,
			frame_width,
			frame_height
		)
		frames.add_frame("default", atlas, durations[i])
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.animation = "default"
	sprite.play()
	sprite.scale = Vector2(3.0, 3.0)
	return sprite

func _add_drop_shadow(sprite: Node2D, offset: Vector2 = Vector2(7, 9)) -> void:
	var shadow: Node2D = sprite.duplicate() as Node2D
	shadow.name = sprite.name + "Shadow"
	shadow.position += offset
	shadow.modulate = Color(0.0, 0.0, 0.0, 0.55)
	shadow.z_index = sprite.z_index - 1
	add_child(shadow)
	if sprite is AnimatedSprite2D:
		shadow.set_meta("shadow_source", sprite.get_instance_id())

func _create_campfire(screen: Vector2) -> void:
	var campfire: AnimatedSprite2D = _make_camp_animation()
	campfire.name = "Campfire"
	campfire.position = Vector2(screen.x * 0.78, screen.y * 0.66)
	campfire.z_index = -1

	var fit := minf(
		(screen.x * 0.20) / (campfire.sprite_frames.get_frame_texture("default", 0).get_width() * campfire.scale.x),
		(screen.y * 0.30) / (campfire.sprite_frames.get_frame_texture("default", 0).get_height() * campfire.scale.y)
	)
	campfire.scale *= fit
	add_child(campfire)
	_add_drop_shadow(campfire, Vector2(8, 12))
	campfire_display = campfire
	menu_collision_targets.append(campfire)

func _create_characters(screen: Vector2) -> void:
	var source: Node = PLAYER_SCENE.instantiate()
	source.set_script(null)
	player_display = source.get_node("AnimatedSprite2D").duplicate() as AnimatedSprite2D
	source.free()
	player_display.name = "MenuPlayer"
	player_display.position = Vector2(screen.x * 0.67, screen.y * 0.70)
	player_display.play("idle")
	player_display.scale = Vector2(4.0, 4.0)
	add_child(player_display)
	menu_collision_targets.append(player_display)
	var ghost: CharacterBody2D = GHOST_SCENE.instantiate() as CharacterBody2D
	ghost.scale = Vector2(3.0, 3.0)
	ghost.set_physics_process(false)
	ghost.collision_layer = 0
	ghost.collision_mask = 0
	ghost.position = Vector2(screen.x * 0.89, screen.y * 0.73)
	add_child(ghost)
	var ghost_sprite: AnimatedSprite2D = ghost.get_node("AnimatedSprite2D")
	ghost_sprite.flip_h = true
	ghost_sprite.play("move")
	ghost_display = ghost_sprite
	menu_collision_targets.append(ghost_sprite)
	baby_display = BABY_SCENE.instantiate() as CharacterBody2D
	baby_display.scale = Vector2(6.0, 6.0)
	baby_display.set_physics_process(false)
	baby_display.collision_layer = 0
	baby_display.collision_mask = 0
	baby_display.position = Vector2(screen.x * 0.78, screen.y * 0.40)
	add_child(baby_display)
	var baby_sprite: AnimatedSprite2D = baby_display.get_node("AnimatedSprite2D")
	baby_sprite.sprite_frames = baby_sprite.sprite_frames.duplicate()
	baby_sprite.sprite_frames.set_animation_loop("hurt", true)
	baby_sprite.sprite_frames.set_animation_speed("hurt", 2.5)
	baby_sprite.play("hurt")
	menu_collision_targets.append(baby_sprite)

func _create_menu_art(screen: Vector2) -> void:
	var title: AnimatedSprite2D = _make_animation(
		"res://title.png",
		2,
		3.0,
		screen.x * 0.43,
		screen.y * 0.28
	)
	title.name = "Title"
	title.position = Vector2(screen.x * 0.24, screen.y * 0.22)
	title.scale *= 1.5
	title.z_index = 10
	add_child(title)
	_add_drop_shadow(title, Vector2(9, 11))
	title_display = title
	menu_collision_targets.append(title)
	play_button = _make_animation(
		"res://play.png",
		2,
		4.0,
		screen.x * 0.25,
		screen.y * 0.17
	)
	play_button.name = "PlayButton"
	play_button.position = Vector2(screen.x * 0.15, screen.y * 0.52)
	play_button.z_index = 10
	add_child(play_button)
	_add_drop_shadow(play_button, Vector2(7, 9))
	menu_collision_targets.append(play_button)
	var nemo_texture: Texture2D = load("res://nemo.png") as Texture2D
	var nemo: Sprite2D = Sprite2D.new()
	nemo.name = "Nemo"
	nemo.texture = nemo_texture
	nemo.position = Vector2(screen.x * 0.15, screen.y * 0.80)
	nemo.z_index = 10
	var nemo_fit: float = minf(
		(screen.x * 0.40) / nemo_texture.get_width(),
		(screen.y * 0.25) / nemo_texture.get_height()
	)
	nemo.scale = Vector2(0.8, 0.8)
	add_child(nemo)
	_add_drop_shadow(nemo, Vector2(8, 10))
	nemo_display = nemo
	menu_collision_targets.append(nemo)

func _spawn_menu_balls(screen: Vector2) -> void:
	var available: int = 24 - menu_balls.size()
	if available <= 0:
		return
	var amount: int = mini(randi_range(1, 3), available)
	for i in range(amount):
		var ball: Area2D = BALL_SCENE.instantiate() as Area2D
		ball.set_script(null)
		ball.monitoring = false
		ball.monitorable = false
		ball.collision_layer = 0
		ball.collision_mask = 0
		var ball_scale: float = randf_range(0.45, 0.65)
		ball.scale = Vector2.ONE * ball_scale
		ball.z_index = 5
		var side: int = randi_range(0, 3)
		var spawn_position: Vector2
		match side:
			0:
				spawn_position = Vector2(-40, randf_range(0, screen.y))
			1:
				spawn_position = Vector2(screen.x + 40, randf_range(0, screen.y))
			2:
				spawn_position = Vector2(randf_range(0, screen.x), -40)
			3:
				spawn_position = Vector2(randf_range(0, screen.x), screen.y + 40)
		ball.global_position = spawn_position
		add_child(ball)
		var destination := Vector2(
			randf_range(screen.x * 0.15, screen.x * 0.85),
			randf_range(screen.y * 0.15, screen.y * 0.85)
		)
		var direction: Vector2 = (destination - spawn_position).normalized()
		var speed: float = randf_range(220.0, 360.0)
		menu_balls.append({
			"node": ball,
			"velocity": direction * speed,
			"radius": 8.0 * ball_scale,
			"rotation_speed": randf_range(-5.0, 5.0),
			"hit_counts": {}
		})

func _process(delta: float) -> void:
	_update_menu_balls(delta)
	for child in get_children():
		if not child.name.ends_with("Shadow"):
			continue
		var source_id: int = child.get_meta("shadow_source", 0)
		var source: Object = instance_from_id(source_id)
		if not is_instance_valid(source):
			continue
		if source is AnimatedSprite2D and child is AnimatedSprite2D:
			child.animation = source.animation
			child.frame = source.frame
			child.frame_progress = source.frame_progress
			child.flip_h = source.flip_h

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var texture: Texture2D = play_button.sprite_frames.get_frame_texture(
				"default",
				play_button.frame
			)
			var button_size: Vector2 = texture.get_size() * play_button.scale
			var button_rect: Rect2 = Rect2(
				play_button.position - button_size * 0.5,
				button_size
			)
			if button_rect.has_point(event.position):
				get_tree().change_scene_to_packed(PLAYER_SCENE)

func _grow_menu_ball(ball: Node2D) -> void:
	var new_scale: float = minf(ball.scale.x * 1.06, 2.2)
	ball.scale = Vector2.ONE * new_scale

func _bounce_from_target(
	ball: Node2D,
	velocity: Vector2,
	radius: float,
	target: Node2D
) -> Vector2:
	var texture: Texture2D
	if target is AnimatedSprite2D:
		var animated := target as AnimatedSprite2D
		texture = animated.sprite_frames.get_frame_texture(
			animated.animation,
			animated.frame
		)
	elif target is Sprite2D:
		texture = (target as Sprite2D).texture
	else:
		return velocity
	if texture == null:
		return velocity
	var target_size: Vector2 = texture.get_size()
	var target_scale: Vector2 = target.global_transform.get_scale().abs()
	target_size *= target_scale
	var rect := Rect2(
		target.global_position - target_size * 0.5,
		target_size
	)
	var closest := Vector2(
		clampf(ball.global_position.x, rect.position.x, rect.end.x),
		clampf(ball.global_position.y, rect.position.y, rect.end.y)
	)
	var difference: Vector2 = ball.global_position - closest
	if difference.length_squared() >= radius * radius:
		return velocity
	var normal: Vector2
	if difference.length_squared() > 0.001:
		normal = difference.normalized()
		ball.global_position = closest + normal * (radius + 1.0)
	else:
		var distances := [
			ball.global_position.x - rect.position.x,
			rect.end.x - ball.global_position.x,
			ball.global_position.y - rect.position.y,
			rect.end.y - ball.global_position.y
		]
		var nearest: int = 0
		for j in range(1, 4):
			if distances[j] < distances[nearest]:
				nearest = j
		match nearest:
			0:
				normal = Vector2.LEFT
				ball.global_position.x = rect.position.x - radius - 1.0
			1:
				normal = Vector2.RIGHT
				ball.global_position.x = rect.end.x + radius + 1.0
			2:
				normal = Vector2.UP
				ball.global_position.y = rect.position.y - radius - 1.0
			3:
				normal = Vector2.DOWN
				ball.global_position.y = rect.end.y + radius + 1.0
	if velocity.dot(normal) < 0.0:
		_grow_menu_ball(ball)
		return velocity.bounce(normal) * 1.03
	return velocity

func _update_menu_balls(delta: float) -> void:
	var screen: Vector2 = get_viewport_rect().size
	ball_spawn_timer -= delta
	if ball_spawn_timer <= 0.0:
		_spawn_menu_balls(screen)
		ball_spawn_timer = randf_range(2.0, 5.0)
	for i in range(menu_balls.size()):
		var data: Dictionary = menu_balls[i]
		var ball: Area2D = data["node"]
		if not is_instance_valid(ball):
			continue
		var velocity: Vector2 = data["velocity"]
		var radius: float = data["radius"]
		ball.global_position += velocity * delta
		ball.rotation += data["rotation_speed"] * delta
		if ball.global_position.x < radius:
			ball.global_position.x = radius
			velocity.x = absf(velocity.x)
			_grow_menu_ball(ball)
		elif ball.global_position.x > screen.x - radius:
			ball.global_position.x = screen.x - radius
			velocity.x = -absf(velocity.x)
			_grow_menu_ball(ball)
		if ball.global_position.y < radius:
			ball.global_position.y = radius
			velocity.y = absf(velocity.y)
			_grow_menu_ball(ball)
		elif ball.global_position.y > screen.y - radius:
			ball.global_position.y = screen.y - radius
			velocity.y = -absf(velocity.y)
			_grow_menu_ball(ball)
		radius = 8.0 * ball.scale.x
		var hit_counts: Dictionary = data["hit_counts"]
		for target in menu_collision_targets:
			if not is_instance_valid(target):
				continue
			var target_id: int = target.get_instance_id()
			if hit_counts.get(target_id, 0) >= 3:
				continue
			var previous_velocity := velocity
			velocity = _bounce_from_target(
				ball,
				velocity,
				radius,
				target
			)
			if velocity != previous_velocity:
				hit_counts[target_id] = hit_counts.get(target_id, 0) + 1
				radius = 8.0 * ball.scale.x
		data["hit_counts"] = hit_counts
		var ball_shadow: Sprite2D = ball.get_node("Shadow")
		ball_shadow.global_position = ball.global_position + Vector2(2, 3)
		ball_shadow.global_rotation = 0.0
		data["velocity"] = velocity
		data["radius"] = radius
		menu_balls[i] = data
