@tool
extends Area3D

@export var field : GravityField

@export var use_gravity := false: 
	set(value):
		if !value: velocity *= 0
		use_gravity = value 
@export var gravity_strength := 0.05
@export var max_speed := 0.1
@export var dampening := .005

const VELOCITY_MULTIPLIER = 0.1

var gravity_dir := Vector3.DOWN
var prev_gravity_dir := Vector3.DOWN

@export var velocity = Vector3.ZERO

func _physics_process(_delta):
	if use_gravity:
		velocity += gravity_dir * gravity_strength
		if abs(velocity.length()) > max_speed: 
			velocity.normalized() * max_speed
		
		velocity = velocity.move_toward(Vector3.ZERO, dampening)
		global_position += velocity * VELOCITY_MULTIPLIER
	
	if field: return
	
	var collisions = get_overlapping_areas()
	
	if collisions.size() > 0 and collisions[0] is GravityField:
		var field_up_dir = -collisions[0].get_gravity_dir_global(global_position)
		if gravity_dir: 
			gravity_dir = field_up_dir
			global_rotation = gravity_dir

func _process(_delta):
	if !field: return
	
	gravity_dir = -field.get_gravity_dir_global(global_position)
	
	#if !prev_gravity_dir.is_equal_approx(gravity_dir): print(gravity_dir * (180 / PI))
	prev_gravity_dir = gravity_dir
	
	#if gravity_dir: look_at(field.global_position, Vector3.FORWARD)
	if gravity_dir is Vector3:
		rotation = gravity_dir
