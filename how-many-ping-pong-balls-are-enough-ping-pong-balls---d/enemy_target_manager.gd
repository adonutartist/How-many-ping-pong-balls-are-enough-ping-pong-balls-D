extends Node
const CELL_SIZE: float = 160.0
var enemy_cells: Dictionary = {}

func _ready() -> void:
	add_to_group("enemy_target_manager")
	refresh_enemy_grid()

func _physics_process(_delta: float) -> void:
	refresh_enemy_grid()

func refresh_enemy_grid() -> void:
	enemy_cells.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		if not enemy.has_method("take_damage"):
			continue
		var cell := Vector2i(
			floori(enemy.global_position.x / CELL_SIZE),
			floori(enemy.global_position.y / CELL_SIZE)
		)
		if not enemy_cells.has(cell):
			enemy_cells[cell] = []
		enemy_cells[cell].append(enemy)

func find_nearest_enemy(search_position: Vector2) -> Node2D:
	var center := Vector2i(
		floori(search_position.x / CELL_SIZE),
		floori(search_position.y / CELL_SIZE)
	)
	var nearest_enemy: Node2D = null
	var nearest_distance: float = INF
	for x in range(-1, 2):
		for y in range(-1, 2):
			var cell := center + Vector2i(x, y)
			var enemies: Array = enemy_cells.get(cell, [])
			for enemy in enemies:
				if not is_instance_valid(enemy):
					continue
				var distance := search_position.distance_squared_to(
					enemy.global_position
				)
				if distance < nearest_distance:
					nearest_distance = distance
					nearest_enemy = enemy
	return nearest_enemy

func get_nearby_enemies(search_position: Vector2) -> Array:
	var center := Vector2i(
		floori(search_position.x / CELL_SIZE),
		floori(search_position.y / CELL_SIZE)
	)
	var nearby: Array = []
	for x in range(-1, 2):
		for y in range(-1, 2):
			var cell := center + Vector2i(x, y)
			var enemies: Array = enemy_cells.get(cell, [])
			for enemy in enemies:
				if is_instance_valid(enemy):
					nearby.append(enemy)
	return nearby
