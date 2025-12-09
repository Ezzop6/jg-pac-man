extends CanvasLayer


func _on_start_game_pressed() -> void:
    GSignals.btn_start_game_pressed.emit()
    GSignals.hide_main_menu_requested.emit(true)
