extends Node3D
class_name PlayerCameraController

var settings : PlayerCameraSettings
var look_direction = Vector2.ZERO

@onready var move_controller: PlayerMovementController = %Body
@onready var camera: Camera3D = %Camera

func _ready():
	if !settings: 
		await SettingsManager.player_camera_settings_loaded
		settings = SettingsManager.player_camera_settings
	
	init_camera()

func _input(event):
	if event is InputEventMouseMotion:
		_pan_camera(event)

func _pan_camera(event: InputEventMouseMotion) -> void:
	var sens = settings.sensitivity if settings else 50.0
	
	look_direction.x += -event.relative.x / 10000. * sens
	look_direction.y += -event.relative.y / 10000. * sens
	look_direction.y = clamp(look_direction.y, deg_to_rad(-89), deg_to_rad(89))
	
	camera.rotation.x = look_direction.y
	move_controller.rotate(
		-move_controller.grav_controller.grav_dir, 
		-event.relative.x / 10000. * sens
		)

func init_camera() -> void:
	settings.changed.connect(_on_settings_changed)
	camera.fov = settings.fov

func _on_settings_changed() -> void:
	camera.fov = settings.fov
