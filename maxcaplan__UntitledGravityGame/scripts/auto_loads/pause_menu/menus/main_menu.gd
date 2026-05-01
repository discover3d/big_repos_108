class_name MainMenuState
extends MenuBaseState

@onready var unpause_button = %UnpauseButton
@onready var settings_button = %SettingsButton
@onready var quit_button = %QuitButton

@export var settings_menu : State

func connect_signals():
	unpause_button.pressed.connect(_on_unpause_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func disconnect_signals():
	unpause_button.pressed.disconnect(_on_unpause_pressed)
	settings_button.pressed.disconnect(_on_settings_pressed)
	quit_button.pressed.disconnect(_on_quit_pressed)

func _ready():
	connect_signals()

func _exit_tree():
	disconnect_signals()

func _on_unpause_pressed():
	GameManager.game_paused = false

func _on_settings_pressed():
	Transitioned.emit(self, settings_menu)

func _on_quit_pressed():
	GameManager.quit_game()
