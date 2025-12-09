extends Node

@onready var container: Node = $Container
@onready var spawner: MultiplayerSpawner = $Spawner


func _ready() -> void:
    GSignals.btn_start_game_pressed.connect(_start_game_pressed)


func _start_game_pressed() -> void:
    var scene_path = spawner.get_spawnable_scene(0)
    if scene_path:
        var scene = load(scene_path)
        var scene_instance = scene.instantiate()
        container.add_child(scene_instance)
        scene_instance.spawn_player()
