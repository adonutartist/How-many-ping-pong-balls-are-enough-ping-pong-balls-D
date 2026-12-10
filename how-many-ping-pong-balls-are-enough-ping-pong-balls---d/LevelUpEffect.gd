extends Node2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Flash.emitting = true
	$Burst.emitting = true
	var timer := get_tree().create_timer(1.6, true)
	timer.timeout.connect(queue_free)
