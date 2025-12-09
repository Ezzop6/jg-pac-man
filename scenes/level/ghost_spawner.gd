extends Node

@onready var container: Node = $Container
@onready var spawner: MultiplayerSpawner = $Spawner
@onready var spawner_position1: Marker2D = $SpawnerPosition1
@onready var spawner_position2: Marker2D = $SpawnerPosition2


var max_ghosts: int = 4
var ghost_idx: int = 0

func _ready() -> void:
    spawn_ghosts(2)

func spawn_ghosts(number_of_ghosts: int) -> void:
    var ghost_scene_path = spawner.get_spawnable_scene(0)
    if ghost_scene_path:
        var scene = load(ghost_scene_path)
        for i in range(number_of_ghosts):
            if get_ghosts_count() >= max_ghosts:
                break
            var instance_name = "Ghost_%d" % ghost_idx
            ghost_idx += 1
            var instance = scene.instantiate()
            instance.name = instance_name
            instance.position = get_spawn_position()
            container.add_child(instance)

func get_spawn_position() -> Vector2:
    var positions = [
        spawner_position1.position,
        spawner_position2.position
    ]
    return positions[randi() % positions.size()]

func get_ghosts_count() -> int:
    return container.get_child_count()
