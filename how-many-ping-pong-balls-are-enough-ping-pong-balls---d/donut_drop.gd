extends Area2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shadow: AnimatedSprite2D = $AnimatedSprite2D/Shadow

func _ready() -> void:
	sprite.play("spin")
	shadow.play("spin")
	body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	shadow.frame = sprite.frame
	shadow.frame_progress = sprite.frame_progress

func _on_body_entered(body: Node2D) -> void:
	if body.get_script() == preload("res://player.gd"):
		body.collect_donut()
		queue_free()
