class_name SettingsMenuState
extends MenuBaseState

@export var main_menu : MenuBaseState

var camera_settings : PlayerCameraSettings
var camera_default_settings : PlayerCameraSettings
var new_camera_settings : PlayerCameraSettings

var graphics_settings : GraphicsSettings
var graphics_default_settings : GraphicsSettings
var new_graphics_settings : GraphicsSettings

# Settings Tabs
@onready var camera_settings_tab : SettingsTab = %Camera
@onready var graphics_settings_tab : SettingsTab = %Graphics

# Buttons
@onready var back_button = %BackButton
@onready var apply_button = %ApplyButton

#
# BUILT IN FUNCITONS
#

func _ready():
	var loaded_cam_settings = await _get_camera_settings()
	camera_settings = loaded_cam_settings[0]
	camera_default_settings = loaded_cam_settings[1]
	
	var loaded_graphics_settings = await _get_graphics_settings()
	graphics_settings = loaded_graphics_settings[0]
	graphics_default_settings = loaded_graphics_settings[1]
	
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func enter():
	super()
	# Create deep copies of settings to be modified
	new_camera_settings = camera_settings.duplicate(true)
	new_graphics_settings = graphics_settings.duplicate(true)
	
	# Pass copies to settings tabs
	camera_settings_tab.add_setting_controls(new_camera_settings, camera_default_settings)
	graphics_settings_tab.add_setting_controls(new_graphics_settings, graphics_default_settings)

func exit():
	super()
	
	camera_settings_tab.remove_setting_controls()
	graphics_settings_tab.remove_setting_controls()
	
	new_camera_settings = null
	new_graphics_settings = null

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("game_pause"):
		await get_tree().process_frame
		Transitioned.emit(self, main_menu)

#
# METHODS
#

func _get_camera_settings() -> Array[PlayerCameraSettings]:
	if !SettingsManager.player_camera_settings:
		await SettingsManager.player_camera_settings_loaded
	
	return [
		SettingsManager.player_camera_settings,
		SettingsManager.player_camera_default_settings,
		]

func _get_graphics_settings() -> Array[GraphicsSettings]:
	if !SettingsManager.graphics_settings:
		await SettingsManager.graphics_settings_loaded
	
	return [
		SettingsManager.graphics_settings,
		SettingsManager.graphics_default_settings,
		]

#
# SIGNAL METHODS
#

func _connect_signals():
	back_button.pressed.connect(_on_back_pressed)
	apply_button.pressed.connect(_on_apply_pressed)

func _disconnect_signals():
	if back_button.pressed.is_connected(_on_back_pressed):
		back_button.pressed.disconnect(_on_back_pressed)
	if apply_button.pressed.is_connected(_on_apply_pressed):
		apply_button.pressed.disconnect(_on_apply_pressed)

func _on_back_pressed():
	Transitioned.emit(self, main_menu)

func _on_apply_pressed():
	camera_settings.update_in_game_settings_from_resource(new_camera_settings)
	graphics_settings.update_in_game_settings_from_resource(new_graphics_settings)




