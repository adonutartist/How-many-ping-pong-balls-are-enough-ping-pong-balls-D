extends Area2D
var rotation_speed: float
@export var speed: float = 550.0
@export var lifetime: float = 4.0
var direction: Vector2 = Vector2.RIGHT
var life_timer: float = 0.0

func _ready() -> void:
	rotation_speed = randf_range(-12.0, 12.0)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation += rotation_speed * delta
	life_timer += delta
	if life_timer >= lifetime:
		queue_free()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
