class_name Collectable extends Area2D

@export var item_data: CollectableItem

@onready var sprite = $Sprite2D
@onready var blink_timer: Timer = $PowerUpBlinkTimer

var blink_state: int = 0

func setup_item(data: CollectableItem) -> void:
    item_data = data
    sprite.texture = item_data.item_texture
    if item_data.item_type == GEnum.CollectableType.POWER_PELLET:
        blink_timer.start()

func _ready() -> void:
    if item_data != null:
        sprite.texture = item_data.item_texture

func collect() -> CollectableItem:
    if item_data.item_type == GEnum.CollectableType.COIN:
        GSignals.play_waka_sound_requested.emit()
    elif item_data.item_type == GEnum.CollectableType.POWER_PELLET:
        GSignals.play_power_pellet_sound_requested.emit()
    elif item_data.item_type == GEnum.CollectableType.FRUIT:
        GSignals.play_eating_fruit_sound_requested.emit()
    queue_free()
    return item_data


func _on_power_up_blink_timer_timeout() -> void:
    blink_state += 1
    sprite.modulate = Color(1, 1, 1, 0.5 + 0.5 * (blink_state % 2))
