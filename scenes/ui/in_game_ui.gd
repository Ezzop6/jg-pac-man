extends CanvasLayer

var player_data: PlayerData

@onready var score_label: Label = $Control/HBoxContainer/ScoreLabel
@onready var lives_label: Label = $Control/HBoxContainer/LivesLabel

func _ready() -> void:
    GSignals.player_collected_item.connect(_on_player_collected_item)
    GSignals.player_lost_life.connect(_on_player_lost_life)
    GSignals.player_set_player_data.connect(_on_set_player_data)

func _on_set_player_data(data: PlayerData) -> void:
    player_data = data
    update_score(player_data.score)
    lives_label.text = "Lives: %d" % player_data.lives

func _on_player_collected_item(_item_data: CollectableItem) -> void:
    update_score(player_data.score)

func update_score(new_score: int) -> void:
    score_label.text = "Score: %d" % new_score

func _on_player_lost_life() -> void:
    lives_label.text = "Lives: %d" % player_data.lives
