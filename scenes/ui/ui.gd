extends Node

@onready var main_menu: CanvasLayer = $MainMenu
@onready var in_game_ui: CanvasLayer = $InGameUI

func _ready() -> void:
    GSignals.hide_main_menu_requested.connect(_on_hide_main_menu_requested)
    main_menu.visible = true
    in_game_ui.visible = false

func _on_hide_main_menu_requested(should_hide: bool) -> void:
    main_menu.visible = not should_hide
    in_game_ui.visible = should_hide
