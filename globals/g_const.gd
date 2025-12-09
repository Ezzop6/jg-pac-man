extends Node

const ID_TILE_ATLAS_BORDER: int = 3

# Scenes
const TSCN_PLAYER: String = "res://scenes/player/player.tscn"

# Tile settings
const TILE_SIZE: Vector2i = Vector2i(32, 32)


# Not implemented yet
# Server configuration
const _DEFAULT_SERVER_PORT: int = 8999
const _DEFAULT_SERVER_HOST: String = "127.0.0.1"

func get_server_port() -> int:
    return OS.get_environment("GAME_SERVER_PORT").to_int() if OS.has_environment("GAME_SERVER_PORT") else _DEFAULT_SERVER_PORT

func get_server_host() -> String:
    return OS.get_environment("GAME_SERVER_HOST") if OS.has_environment("GAME_SERVER_HOST") else _DEFAULT_SERVER_HOST
