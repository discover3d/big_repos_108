extends Node

var graphics_settings : GraphicsSettings

#
# BUILT IN FUNCTIONS
#

func _ready():
	if !graphics_settings:
		await SettingsManager.graphics_settings_loaded
	
	graphics_settings = SettingsManager.graphics_settings 
	
	apply_graphics_settings(graphics_settings)
	_connect_signals()

func _unhandled_input(event):
	if event.is_action_pressed("toggle_fullscreen"):
		if !graphics_settings:
			await SettingsManager.graphics_settings_loaded
		
		graphics_settings.fullscreen = !graphics_settings.fullscreen

func _exit_tree():
	_disconnect_signals()

#
# METHODS
#

func apply_graphics_settings(graphics_settings: GraphicsSettings):
	var window_mode = DisplayServer.WINDOW_MODE_FULLSCREEN if graphics_settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(window_mode)

#
# SIGNAL FUNCTIONS
#

func _connect_signals():
	graphics_settings.changed.connect(_on_graphics_settings_changed)

func _disconnect_signals():
	if graphics_settings.changed.is_connected(_on_graphics_settings_changed):
		graphics_settings.changed.disconnect(_on_graphics_settings_changed)

func _on_graphics_settings_changed():
	apply_graphics_settings(graphics_settings)
