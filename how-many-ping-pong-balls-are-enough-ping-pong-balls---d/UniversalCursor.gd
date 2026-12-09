extends CanvasLayer
var normal_cursor: Texture2D = preload("res://cursor.png")
var pressed_cursor: Texture2D = preload("res://clickvariant.png")
var cursor_sprite: Sprite2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	cursor_sprite = Sprite2D.new()
	cursor_sprite.centered = false
	cursor_sprite.texture = normal_cursor
	cursor_sprite.scale = Vector2(0.8, 0.8)
	add_child(cursor_sprite)

func _process(_delta: float) -> void:
	cursor_sprite.global_position = get_viewport().get_mouse_position()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		cursor_sprite.texture = pressed_cursor
		cursor_sprite.scale = Vector2(3.0, 3.0)
	else:
		cursor_sprite.texture = normal_cursor
		cursor_sprite.scale = Vector2(0.8, 0.8)
