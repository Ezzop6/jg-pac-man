class_name MapData extends Resource

@export var map_name: String = "Default Map"
@export var map_size: Vector2i = Vector2i(20, 15)

func get_player_start_position() -> Vector2i:
    return Vector2i(5, 5)
