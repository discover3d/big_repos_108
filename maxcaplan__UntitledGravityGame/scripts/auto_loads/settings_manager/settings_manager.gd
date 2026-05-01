extends Node

const SAVE_PATH := "user://settings/"
const DEFAULT_PATH := "res://resources/settings/"

const FILE_NAMES := {
	player_camera_settings = "player_camera_settings.tres",
	graphics_settings = "graphics_settings.tres"
}

var player_camera_default_settings : PlayerCameraSettings
var player_camera_settings : PlayerCameraSettings

var graphics_default_settings : GraphicsSettings
var graphics_settings : GraphicsSettings

signal player_camera_settings_loaded
signal graphics_settings_loaded

#
# BUILT IN FUNCTIONS
#

func _ready():
	# Load graphics settings
	var graphics_resources = get_settings_resources(FILE_NAMES.graphics_settings) as Array[GraphicsSettings]
	graphics_default_settings = graphics_resources[0]
	graphics_settings = graphics_resources[1]
	graphics_settings_loaded.emit()
	
	# Load player camera settings 
	var camera_resources = get_settings_resources(FILE_NAMES.player_camera_settings) as Array[PlayerCameraSettings]
	player_camera_default_settings = camera_resources[0]
	player_camera_settings = camera_resources[1]
	player_camera_settings_loaded.emit()

#
# METHODS
#

# Returns an array of settings resources. 
# The first element is the default settings.
# the second element is the user settings. 
func get_settings_resources(
	file_name: String, 
	save_path: String = SAVE_PATH, 
	default_path: String = DEFAULT_PATH
	) -> Array[Resource]:
	var resources: Array[Resource] = []
	resources.append(load(default_path + file_name))
	var exists := ResourceLoader.exists(save_path + file_name)
	
	if exists:
		resources.append(load(save_path + file_name))
	else:
		resources.append(load(default_path + file_name).duplicate(true))
	
	return resources

# Saves a settings resource
func save_settings_resource(
	resource: Resource,
	file_name: String, 
	save_path: String = SAVE_PATH 
	) -> void:
	var mkdir_res = DirAccess.make_dir_absolute(save_path)
	var save_res = ResourceSaver.save(resource, save_path + file_name) 
	assert(save_res == OK)
	if save_res != OK: assert(mkdir_res)

func save_all_settings() -> void:
	if player_camera_settings: 
		save_settings_resource(player_camera_settings, FILE_NAMES.player_camera_settings)
	
	if graphics_settings:
		save_settings_resource(graphics_settings, FILE_NAMES.graphics_settings)





