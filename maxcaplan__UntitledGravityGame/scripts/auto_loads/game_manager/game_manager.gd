extends Node
class_name GameManagerSingleton

var game_paused := false : set = set_game_pause

@export var auto_add_player_to_level = false
@onready var level_manager : LevelManager = %LevelManager

var player : Player = preload("res://scenes/player/player.tscn").instantiate()

#
# BUILT IN FUNCTIONS
#

func _ready():
	get_tree().set_auto_accept_quit(false)
	game_paused = false
	
	# Add player to level if a level is loaded
	if auto_add_player_to_level:
		if !level_manager.current_level: await level_manager.level_loaded
		if level_manager.current_level.player_spawns.size() > 0:
			add_child(player)
			var spawn = level_manager.current_level.player_spawns[0]
			level_manager.current_level.spawn_player(player, spawn)
		else: printerr("No player spawn found in level")

func _unhandled_input(event):
	if event.is_action_pressed("game_pause"):
		if !game_paused:
			game_paused = true
		elif PauseMenu.menus.current_state is MainMenuState:
			game_paused = false

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()

#
# METHODS
#

func set_game_pause(value: bool):	
	get_tree().paused = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	PauseMenu.visible = value
	game_paused = value

func quit_game() -> void:
	SettingsManager.save_all_settings()
	get_tree().quit()
