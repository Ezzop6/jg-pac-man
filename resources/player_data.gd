class_name PlayerData extends Resource

@export var player_id: int = -1
@export var lives: int = 3: set = _set_lives, get = _get_lives
@export var score: int = 0: set = _set_score, get = _get_score
@export var player_name: String = "Player"
@export var player_color: Color = Color(1, 1, 0)

func to_dict() -> Dictionary:
    return {
        "player_id": player_id,
        "score": score,
        "player_name": player_name,
    }

func from_dict(data: Dictionary) -> void:
    player_id = data.get("player_id", -1)
    score = data.get("score", 0)
    player_name = data.get("player_name", "Player")

func lost_life() -> void:
    lives = max(lives - 1, 0)
    GSignals.player_lost_life.emit()
    GSignals.play_death_sound_requested.emit()
    if lives <= 0:
        GSignals.player_died.emit()


func _set_lives(value: int) -> void:
    lives = max(value, 0)

func _get_lives() -> int:
    return lives


func _set_score(value: int) -> void:
    score = max(value, 0)

func _get_score() -> int:
    return score

func player_collected_item(item: CollectableItem) -> void:
    score += item.item_value
    GSignals.player_collected_item.emit(item)
    if item.item_type != GEnum.CollectableType.COIN:
        GSignals.player_eaten_power_up.emit(item)
