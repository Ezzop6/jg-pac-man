extends Node

@onready var waka_sound: Node = $WakaSound

var waka_index: int
var mutted: bool = false
func _ready() -> void:
    waka_index = 0
    GSignals.play_waka_sound_requested.connect(_on_play_waka_sound_requested)
    GSignals.play_death_sound_requested.connect(_on_play_death_sound_requested)
    GSignals.play_power_pellet_sound_requested.connect(_on_play_power_pellet_sound_requested)
    GSignals.play_eating_fruit_sound_requested.connect(_on_play_eating_fruit_sound_requested)
    GSignals.play_eating_ghost_sound_requested.connect(_on_play_eating_ghost_sound_requested)
    GSignals.btn_start_game_pressed.connect(_on_intro_requested)

    for child in waka_sound.get_children():
        child.volume_db = -15

func _on_play_waka_sound_requested() -> void:
    waka_sound.get_child(waka_index).call("play")
    waka_index = (waka_index + 1) % waka_sound.get_child_count()

func _on_play_death_sound_requested() -> void:
    $DeathSound.play()

func _on_play_power_pellet_sound_requested() -> void:
    $PowerPelletSound.play()

func _on_play_eating_fruit_sound_requested() -> void:
    $EatingFruitSound.play()

func _on_intro_requested() -> void:
    $IntroMusic.play()


func _on_play_eating_ghost_sound_requested() -> void:
    $EatingGhostSound.play()
