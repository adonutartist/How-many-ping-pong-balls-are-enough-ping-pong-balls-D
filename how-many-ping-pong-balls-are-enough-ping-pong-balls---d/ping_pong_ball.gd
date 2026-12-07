extends Area2D
var rotation_speed: float
@export var speed: float = 400.0
@export var lifetime: float = 4.0
var direction: Vector2 = Vector2.RIGHT
var life_timer: float = 0.0

func _ready() -> void:
	rotation_speed = randf_range(-12.0, 12.0)
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation += rotation_speed * delta
	$Shadow.global_position = global_position + Vector2(2, 3)
	$Shadow.global_rotation = 0.0
	life_timer += delta
	if life_timer >= lifetime:
		queue_free()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1, global_position)
		queue_free()
