extends Node


@onready var container: Node = $Container
@onready var spawner: MultiplayerSpawner = $Spawner


func spawn_collectables_at_positions(positions: Array[Vector2i], items: Array[CollectableItem]) -> void:
    for pos in positions:
        var spawn_pos = pos * GConst.TILE_SIZE + GConst.TILE_SIZE / 2
        var instance_name = "Collectable_%d_%d" % [pos.x, pos.y]
        var item = items.pop_front()
        _spawn_collectable(spawn_pos, instance_name, item)

func _spawn_collectable(position: Vector2i, instance_name: String, item: CollectableItem) -> void:
    if not item.item_texture:
        return
    var scene_path = spawner.get_spawnable_scene(0)
    if scene_path:
        var scene = load(scene_path)
        var instance = scene.instantiate()
        instance.name = instance_name
        instance.position = position
        container.add_child(instance)
        instance.setup_item(item)
