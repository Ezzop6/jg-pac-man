extends Node

enum CollectableType {
    COIN,
    POWER_PELLET,
    FRUIT,
}
enum ClientRole {
    PLAYER,
    PLAYER_DEBUG,
    SERVER_HEADLESS,
}

enum ConnectionStatus {
    UNKNOWN,
    DISCONNECTED,
    CONNECTING,
    CONNECTED,
}
