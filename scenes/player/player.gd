class_name Player extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var immortal_timer: Timer = $ImmortalTimer
@onready var dead_blinking_timer: Timer = $DeadBlinkingTimer
@onready var power_up_timer: Timer = $PowerUpEatenTimer

# data
var player_data: PlayerData

# movement
var tile_size: Vector2 = Vector2(GConst.TILE_SIZE)
var speed: float = 200.0

var current_direction: Vector2 = Vector2.ZERO
var next_direction: Vector2 = Vector2.ZERO

var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false

var target_rotation: float = 0.0
var rotation_speed: float = 15.0

var is_flipping: bool = false
var flip_progress: float = 0.0
var flip_speed: float = 8.0
var flipping: String = ""

# immortality and death
var is_immortal: bool = false
var immortality_duration: float = 2.0
var blink_count: int = 0
var max_blinks: int = 5
var power_pellet_active: bool = false

func _ready() -> void:
    position = _snap_to_tile_center(position)
    target_position = position
    
    current_direction = Vector2.RIGHT
    next_direction = Vector2.RIGHT
    target_rotation = 0.0
    sprite.rotation_degrees = 0.0
    
    GSignals.player_touched_ghost.connect(_on_player_touched_ghost)
    GSignals.player_set_player_data.connect(_on_set_player_data)
    GSignals.player_died.connect(_on_player_died)
    GSignals.player_eaten_power_up.connect(_on_power_up_eaten)
    
    if _can_move_in_direction(current_direction):
        target_position = position + current_direction * tile_size
        is_moving = true
    

func _on_set_player_data(data: PlayerData) -> void:
    player_data = data

func _physics_process(delta: float) -> void:
    if not is_multiplayer_authority():
        return
    
    _read_input()
    _handle_tile_movement(delta)
    _handle_rotation(delta)


func _read_input() -> void:
    if Input.is_action_pressed("ui_right") or Input.is_action_just_pressed("move_right"):
        next_direction = Vector2.RIGHT
    elif Input.is_action_pressed("ui_left") or Input.is_action_just_pressed("move_left"):
        next_direction = Vector2.LEFT
    elif Input.is_action_pressed("ui_up") or Input.is_action_just_pressed("move_up"):
        next_direction = Vector2.UP
    elif Input.is_action_pressed("ui_down") or Input.is_action_just_pressed("move_down"):
        next_direction = Vector2.DOWN


func _handle_tile_movement(delta: float) -> void:
    if _is_at_tile_center():
        if next_direction != Vector2.ZERO and _can_move_in_direction(next_direction):
            var old_direction = current_direction
            current_direction = next_direction
            _set_target_rotation(current_direction, old_direction)
        
        if current_direction != Vector2.ZERO and not _can_move_in_direction(current_direction):
            current_direction = Vector2.ZERO
            is_moving = false
        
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
    if collider.is_in_group("ghosts"):
        return true
    return false


func _set_target_rotation(dir: Vector2, old_dir: Vector2 = Vector2.ZERO) -> void:
    var new_rotation = 0.0
    
    if dir == Vector2.RIGHT:
        new_rotation = 0.0
    elif dir == Vector2.LEFT:
        new_rotation = 180.0
    elif dir == Vector2.UP:
        new_rotation = 270.0
    elif dir == Vector2.DOWN:
        new_rotation = 90.0
    
    var angle_diff = abs(new_rotation - target_rotation)
    if angle_diff == 180.0 or (angle_diff > 170.0 and angle_diff < 190.0):
        if (old_dir == Vector2.LEFT and dir == Vector2.RIGHT) or (old_dir == Vector2.RIGHT and dir == Vector2.LEFT):
            flipping = "horizontal"
        elif (old_dir == Vector2.UP and dir == Vector2.DOWN) or (old_dir == Vector2.DOWN and dir == Vector2.UP):
            flipping = "horizontal"
        
        is_flipping = true
        flip_progress = 0.0
    
    target_rotation = new_rotation


func _handle_rotation(delta: float) -> void:
    if is_flipping:
        flip_progress += flip_speed * delta
        
        if flip_progress >= 1.0:
            is_flipping = false
            flip_progress = 1.0
            sprite.rotation_degrees = target_rotation
            sprite.scale = Vector2.ONE
        else:
            var t = flip_progress
            var scale_factor = abs(cos(t * PI))
            
            if flipping == "horizontal":
                sprite.scale.x = scale_factor
                if t >= 0.5:
                    sprite.rotation_degrees = target_rotation
    else:
        var current = sprite.rotation_degrees
        var diff = target_rotation - current
        
        while diff > 180:
            diff -= 360
        while diff < -180:
            diff += 360
        
        sprite.rotation_degrees += diff * rotation_speed * delta
        
        sprite.scale = Vector2.ONE


func _on_collectables_area_area_entered(area: Area2D) -> void:
    if area is Collectable:
        var item = area.collect()
        player_data.player_collected_item(item)

func _on_player_touched_ghost(ghost: Ghost) -> void:
    if power_pellet_active:
        var item = CollectableItem.new()
        item.item_type = GEnum.CollectableType.COIN
        item.item_value = ghost.speed
        player_data.player_collected_item(item)
        ghost.kill()
        return
    if is_immortal:
        return
    player_data.lost_life()
    start_immortality(immortality_duration)
    initiate_blinking_when_dead()

func _on_player_died() -> void:
    queue_free()


func start_immortality(duration: float) -> void:
    is_immortal = true
    immortal_timer.wait_time = duration
    immortal_timer.one_shot = true
    immortal_timer.start()

func _on_immortal_timeout() -> void:
    is_immortal = false

func initiate_blinking_when_dead() -> void:
    if blink_count >= max_blinks:
        blink_count = 0
        return
    blink_count += 1
    sprite.modulate = Color(1, 0, 0, 0.5)
    dead_blinking_timer.wait_time = 0.2
    dead_blinking_timer.one_shot = true
    dead_blinking_timer.start()

func _on_dead_blinking_timeout() -> void:
    sprite.modulate = Color(1, 1, 1)
    initiate_blinking_when_dead()

func _on_power_up_eaten(power_up: CollectableItem) -> void:
    if power_up.item_type == GEnum.CollectableType.POWER_PELLET:
        start_immortality(power_up.power_up_duration)
        power_up_timer.wait_time = power_up.power_up_duration
        power_up_timer.one_shot = true
        power_up_timer.start()
        _start_power_up_effect()

func _start_power_up_effect() -> void:
    power_pellet_active = true
    var pulse_tween = create_tween()
    pulse_tween.set_loops()
    pulse_tween.tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.3)
    pulse_tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.3)
    
    var color_tween = create_tween()
    color_tween.set_loops()
    color_tween.tween_property(sprite, "modulate", Color(0.7, 0.7, 0.7, 1.0), 0.2)
    color_tween.tween_property(sprite, "modulate", Color(1.0, 0.7, 1.0, 1.0), 0.2)
    
    set_meta("pulse_tween", pulse_tween)
    set_meta("color_tween", color_tween)
    

func _on_power_up_eaten_timer_timeout() -> void:
    power_pellet_active = false
    GSignals.player_lost_power_up.emit()
    _stop_power_up_effect()

    var fade_tween = create_tween()
    fade_tween.tween_property(sprite, "modulate", player_data.player_color, 0.5)
    fade_tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.3)


func _stop_power_up_effect() -> void:
    if has_meta("pulse_tween"):
        var pulse_tween = get_meta("pulse_tween")
        if pulse_tween:
            pulse_tween.kill()
        remove_meta("pulse_tween")

    if has_meta("color_tween"):
        var color_tween = get_meta("color_tween")
        if color_tween:
            color_tween.kill()
        remove_meta("color_tween")

    sprite.modulate = player_data.player_color
