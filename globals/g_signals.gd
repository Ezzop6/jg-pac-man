extends Node


# Button signals
signal btn_start_game_pressed

# player signals
signal player_collected_item(item_data: CollectableItem)
signal player_eaten_power_up(item_data: CollectableItem)
signal player_lost_power_up()
signal player_set_player_data(player_data: PlayerData)
signal player_touched_ghost(ghost: Ghost)
signal player_lost_life()
signal player_died()

# Hide menu signals
signal hide_main_menu_requested(bool: bool)

# Audio signals
signal play_waka_sound_requested()
signal play_death_sound_requested()
signal play_power_pellet_sound_requested()
signal play_eating_fruit_sound_requested()
signal play_eating_ghost_sound_requested()
