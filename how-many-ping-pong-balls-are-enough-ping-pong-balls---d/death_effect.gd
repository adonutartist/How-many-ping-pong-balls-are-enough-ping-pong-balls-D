extends Node2D
const FIRE_TEXTURES: Array[Texture2D] = [
	preload("res://BloodFire.png"),
	preload("res://CherryFire.png"),
	preload("res://NutFire.png"),
	preload("res://Skelefire.png"),
	preload("res://StickyFire.png")
]
const SPLATTER_LIFETIME := 30.0
const SPLATTER_FADE_DURATION := 3.0
var splatter_timer: float = 0.0
var splatter_fading := false
const SPLATTER_TEXTURE = preload("res://Splatters.png")
const FIRE_COLORS: Array[Color] = [
	Color("#ff3030"),
	Color("#ff55a8"),
	Color("#ff9b35"),
	Color("#a45bff"),
	Color("#75dc45")
]
const FRAME_SIZE := 16
const FRAME_COUNT := 6
const FRAME_RATE := 12.0
var elapsed := 0.0
var fire_sprite: Sprite2D
var splatter_sprite: Sprite2D

func _ready() -> void:
	add_to_group("death_effects")
	z_index = -1
	var variant := randi_range(0, FIRE_TEXTURES.size() - 1)
	match variant:
		0:
			SoundManager.play_sfx("bloodsplosion")
		1:
			SoundManager.play_sfx("cherry")
		2:
			SoundManager.play_sfx("nut_explode")
		3:
			SoundManager.play_sfx("skeleton_explosion")
		4:
			SoundManager.play_sfx("sticky_boom")
	splatter_sprite = Sprite2D.new()
	splatter_sprite.texture = SPLATTER_TEXTURE
	splatter_sprite.region_enabled = true
	var splatter_variant := randi_range(0, 3)
	var splatter_x := (splatter_variant % 2) * 32
	var splatter_y := (splatter_variant / 2) * 32
	splatter_sprite.region_rect = Rect2(
		splatter_x, splatter_y, 32, 32
	)
	splatter_sprite.modulate = FIRE_COLORS[variant]
	splatter_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var splatter_scale := randf_range(0.85, 1.25)
	splatter_sprite.scale = Vector2.ONE * splatter_scale
	add_child(splatter_sprite)
	fire_sprite = Sprite2D.new()
	fire_sprite.texture = FIRE_TEXTURES[variant]
	fire_sprite.region_enabled = true
	fire_sprite.region_rect = Rect2(0, 0, 16, 16)
	fire_sprite.scale = Vector2(3.5, 3.5)
	fire_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fire_sprite.z_index = 0
	add_child(fire_sprite)

func _process(delta: float) -> void:
	elapsed += delta
	var frame := int(elapsed * FRAME_RATE)
	if frame >= FRAME_COUNT:
		fire_sprite.visible = false
	else:
		fire_sprite.region_rect = Rect2(
			(frame % 2) * FRAME_SIZE,
			(frame / 2) * FRAME_SIZE,
			FRAME_SIZE,
			FRAME_SIZE
		)
	splatter_timer += delta
	if splatter_timer >= SPLATTER_LIFETIME - SPLATTER_FADE_DURATION \
	and not splatter_fading:
		splatter_fading = true
		var fade := create_tween()
		fade.tween_property(
			splatter_sprite,
			"modulate:a",
			0.0,
			SPLATTER_FADE_DURATION
		)
		fade.tween_callback(queue_free)
