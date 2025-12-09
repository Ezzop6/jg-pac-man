extends CharacterBody2D
class_name Ghost

@onready var sprite = $AnimatedSprite2D



var tile_size: Vector2 = Vector2(GConst.TILE_SIZE)
var speed: float = 150.0

var current_direction: Vector2 = Vector2.ZERO
var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false

var player: Player = null

var possible_directions: Array[Vector2] = [
	Vector2.RIGHT,
	Vector2.LEFT,
	Vector2.UP,
	Vector2.DOWN
]

var color_normal: Color


func _ready() -> void:
	position = _snap_to_tile_center(position)
	target_position = position
	GSignals.player_eaten_power_up.connect(_player_active_power_pellet)
	GSignals.player_lost_power_up.connect(_player_inactive_power_pellet)
	set_random_ghost_color()
	add_to_group("ghosts")
	
	call_deferred("_find_player")
	
	current_direction = possible_directions[randi() % possible_directions.size()]
	if _can_move_in_direction(current_direction):
		target_position = position + current_direction * tile_size
		is_moving = true

func set_random_ghost_color() -> void:
	var colors = [
		Color.RED,
		Color.PINK,
		Color.CYAN,
		Color.ORANGE
	]
	color_normal = colors[randi() % colors.size()]
	sprite.modulate = color_normal

func _player_active_power_pellet(_item_data: CollectableItem) -> void:
	sprite.modulate = Color(0.5, 0.5, 1.0)

func _player_inactive_power_pellet() -> void:
	sprite.modulate = color_normal


func _find_player() -> void:
	var players = get_tree().get_nodes_in_group("players")
	if players.size() > 0:
		player = players[0]


func _physics_process(delta: float) -> void:
	if player == null:
		_find_player()
		return
	
	_handle_tile_movement(delta)


func _handle_tile_movement(delta: float) -> void:
	if _is_at_tile_center():
		var available_directions = _get_available_directions()
		
		if not current_direction in available_directions or _is_intersection(available_directions):
			_choose_best_direction(available_directions)
		
		if current_direction != Vector2.ZERO:
			target_position = position + current_direction * tile_size
			is_moving = true
	
	if is_moving:
		var move_vector = (target_position - position).normalized()
		velocity = move_vector * speed
		
		var distance_to_target = position.distance_to(target_position)
		var move_distance = speed * delta
		
		if distance_to_target <= move_distance:
			position = target_position
			velocity = Vector2.ZERO
			is_moving = false
		else:
			move_and_slide()


func _get_available_directions() -> Array[Vector2]:
	var available: Array[Vector2] = []
	
	for dir in possible_directions:
		if _can_move_in_direction(dir):
			available.append(dir)
	
	return available


func _is_intersection(available_dirs: Array[Vector2]) -> bool:
	var dirs_without_opposite = available_dirs.filter(
		func(dir): return dir != -current_direction
	)
	
	return dirs_without_opposite.size() > 1


func _choose_best_direction(available_dirs: Array[Vector2]) -> void:
	if player == null or available_dirs.is_empty():
		return
	
	var direction_to_player = player.position - position
	
	var best_direction = current_direction
	var best_score = - INF
	
	for dir in available_dirs:
		var is_opposite = (dir == -current_direction)
		
		var score = dir.dot(direction_to_player.normalized())
		
		if is_opposite:
			score -= 2.0
		
		if score > best_score:
			best_score = score
			best_direction = dir
	
	current_direction = best_direction


func _is_at_tile_center() -> bool:
	var snapped_pos = _snap_to_tile_center(position)
	return position.distance_to(snapped_pos) < 1.0


func _snap_to_tile_center(pos: Vector2) -> Vector2:
	var tile_x = floor(pos.x / tile_size.x) * tile_size.x + tile_size.x / 2
	var tile_y = floor(pos.y / tile_size.y) * tile_size.y + tile_size.y / 2
	return Vector2(tile_x, tile_y)


func _can_move_in_direction(dir: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		position,
		position + dir * tile_size
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [self]
	
	var result = space_state.intersect_ray(query)
	if result.is_empty():
		return true
	
	var collider = result.get("collider")
	if collider and collider.is_in_group("players"):
		return true
	
	return false


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("players"):
		GSignals.player_touched_ghost.emit(self)

func kill() -> void:
	GSignals.play_eating_ghost_sound_requested.emit()
	queue_free()
