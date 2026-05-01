extends Node3D

@onready var camera : Camera3D = %Camera
@export var control := false
@export var move_speed = 1.0
@export var camera_sensitivity := 50.

@export var time_scale := 1.

func _process(_delta):
	if !control: return
	Engine.time_scale = time_scale
	camera.make_current()
	
	var input_dir_x = Input.get_axis("debug_left", "debug_right")
	var input_dir_y = Input.get_axis("debug_down", "debug_up")
	var input_dir_z = Input.get_axis("debug_forward", "debug_backward")
	
	var input_dir = Vector3(input_dir_x, input_dir_y, input_dir_z).normalized()
	
	position += (input_dir * move_speed) / 10

func _input(event: InputEvent):
	if !(event is InputEventMouseMotion): return
	
	camera.rotation.x += -event.relative.y / 10000. * camera_sensitivity
	camera.rotation.y += -event.relative.x / 10000. * camera_sensitivity
	
	camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-89), deg_to_rad(89))
