extends Node2D

@export var power_ups: Array[CollectableItem] = []

@onready var container: Node = $Players/Container
@onready var spawner: MultiplayerSpawner = $Players/Spawner
@onready var spawn_points: Node = $Spawn
@onready var ghost_spawner: Node = $GhostSpawner
@onready var power_up_spawn_points: Node = $PowerUPS
@onready var no_spawn_areas: Node = $NoSpawnAreas
@onready var collectable_spawner: Node = $Collectables
@onready var tile_map: TileMapLayer = $TileMapLayer


var coin_data: CollectableItem = preload("res://resources/collectable_item/coin.tres")
var power_pellet_data: CollectableItem = preload("res://resources/collectable_item/power_pellet.tres")


func spawn_collectables() -> void:
    var used: Array[Vector2i] = tile_map.get_used_cells()
    var empty: Array[Vector2i] = []
    var rect_size = tile_map.get_used_rect().size

    var no_spawn_positions: Array[Vector2] = get_no_spawn_area_positions()

    for x in range(rect_size.x):
        for y in range(rect_size.y):
            var cell_pos = Vector2i(x + tile_map.get_used_rect().position.x, y + tile_map.get_used_rect().position.y)
            if no_spawn_positions.has(
                Vector2(cell_pos.x * GConst.TILE_SIZE.x + GConst.TILE_SIZE.x \
                 / 2, cell_pos.y * GConst.TILE_SIZE.y + GConst.TILE_SIZE.y / 2)):
                continue
            if not used.has(cell_pos):
                empty.append(cell_pos)
    
    for spawn in get_spawn_point_positions():
        var grid_pos = Vector2i(floor(spawn.x / GConst.TILE_SIZE.x), floor(spawn.y / GConst.TILE_SIZE.y))
        if empty.has(grid_pos):
            empty.erase(grid_pos)
    
    var power_pellet_positions: Array[Vector2i] = []
    for pos in get_power_up_spawn_point_positions():
        var grid_pos = Vector2i(floor(pos.x / GConst.TILE_SIZE.x), floor(pos.y / GConst.TILE_SIZE.y))
        if empty.has(grid_pos):
            power_pellet_positions.append(grid_pos)
            empty.erase(grid_pos)
    
    var positions: Array[Vector2i] = []
    var items: Array[CollectableItem] = []
    
    for pos in empty:
        positions.append(pos)
        var coin = coin_data.duplicate()
        coin.grid_position = pos
        items.append(coin)
    
    for pos in power_pellet_positions:
        positions.append(pos)
        var pellet = power_pellet_data.duplicate()
        pellet.grid_position = pos
        items.append(pellet)
    
    collectable_spawner.spawn_collectables_at_positions(positions, items)


func spawn_player() -> void:
    var scene_path = spawner.get_spawnable_scene(0)
    var player_data: PlayerData = PlayerData.new()
    if scene_path:
        var scene = load(scene_path)
        var instance = scene.instantiate()
        instance.position = get_random_player_spawn_position()
        container.add_child(instance)

    spawn_collectables()
    GSignals.player_set_player_data.emit(player_data)


func get_spawn_point_positions() -> Array[Vector2]:
    var positions: Array[Vector2] = []
    for child in spawn_points.get_children():
        positions.append(child.position)
    return positions

func get_no_spawn_area_positions() -> Array[Vector2]:
    var positions: Array[Vector2] = []
    for child in no_spawn_areas.get_children():
        positions.append(child.position)
    return positions

func get_power_up_spawn_point_positions() -> Array[Vector2]:
    var positions: Array[Vector2] = []
    for child in power_up_spawn_points.get_children():
        positions.append(child.position)
    return positions


func get_random_player_spawn_position() -> Vector2:
    var children = spawn_points.get_children()
    var random_point = children[randi() % children.size()]
    var pos = random_point.position
    random_point.queue_free()
    return pos


func _on_ghost_spaw_timout_timeout() -> void:
    ghost_spawner.spawn_ghosts(1)
