extends Node2D
const PLAYER_SCENE: PackedScene = preload("res://Player.tscn")
const GHOST_SCENE: PackedScene = preload("res://Enemy.tscn")
const BABY_SCENE: PackedScene = preload("res://BabyEnemy.tscn")
var play_button: AnimatedSprite2D
var player_display: AnimatedSprite2D
var baby_display: CharacterBody2D

func _ready() -> void:
	var screen: Vector2 = get_viewport_rect().size
	_create_background(screen)
	_create_campfire(screen)
	_create_characters(screen)
	_create_menu_art(screen)

func _create_background(screen: Vector2) -> void:
	var source: Node = PLAYER_SCENE.instantiate()
	source.set_script(null)
	var ground: TileMapLayer = source.get_node("World/Ground").duplicate() as TileMapLayer
	source.free()
	var background: Node2D = Node2D.new()
	background.name = "MenuBackground"
	background.position = Vector2(screen.x * 0.75, screen.y * 0.5)
	background.scale = Vector2(3, 3)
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

func _process(_delta: float) -> void:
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
