# Resource for all values that determin the movement properties of the player
extends Resource
class_name PlayerMovementProperties

@export var gravity := 9.8
@export var max_fall_speed := 10

@export_group("Ground")
@export var walk_speed := 5.0
@export var walk_acceleration := 2.0
@export var walk_friction := 3.0
@export var run_speed := 7.5
@export var run_acceleration := 2.0
@export var crouch_speed := 2.0
@export var crouch_acceleration := 1.0
@export var crouch_friction := 3.0

@export_group("Jump")
@export var jump_velocity := 4.5

@export_group("Air")
@export var air_speed := 5.0
@export var air_acceleration := 2.0
@export var air_friction := 2.0
