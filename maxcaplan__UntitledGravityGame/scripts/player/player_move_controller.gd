class_name PlayerMovementController
extends CharacterBody3D

@export var debug := false

var rel_vel := Vector3.ZERO

@onready var grav_controller : PlayerGravityController = %GravityController
@onready var cam_controller : PlayerCameraController = %Head

#
# BUILT IN FUNCTIONS
#

func _process(_delta):
	if debug or DebugManager.draw_player_debug:
		# Gravity direction
		DebugDraw3D.draw_arrow_line(
			position, 
			position + grav_controller.grav_dir, 
			Color(1, 1, 1), 
			0.1
			)
		# Player velocity
		DebugDraw3D.draw_arrow_line(
			position + (grav_controller.grav_dir * 0.5), 
			position + (grav_controller.grav_dir * 0.5) + velocity, 
			Color(1, 0, 0), 0.1
			)

func _physics_process(delta):
	# Set CharacterBody up_direction to gravity direction
	up_direction = -grav_controller.grav_dir
	
	# Get player movement
	var input = get_input()
	var move_vel = get_move_vel(input)
	
	# Update relative velocity
	rel_vel.x = move_vel.x
	rel_vel.z = move_vel.y
	
	rel_vel = apply_gravity(rel_vel)
	
	# Handle player jump
	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		rel_vel.y = 30
	
	# Set velocity to relative velocity transformed by player basis
	velocity = transform.basis * rel_vel

	move_and_slide()
	
	# Set the relative velocity to the remaining player velocity 
	rel_vel = get_rel_velocity(velocity, transform.basis)
	
	# Get new transform aligned to gravity direction
	var xform = grav_controller.align_transform_to_grav_dir(transform)
	
	# Interpolate player transform to transform aligned to gravity direction
	var interpolation = 16 if is_on_floor() else 8
	transform = transform.interpolate_with(xform, interpolation * delta)

#
# METHODS
#

# Returns Vector2 of player input axes
func get_input() -> Vector2:
	var left_right = Input.get_axis("player_move_left", "player_move_right")
	var back_forward = -Input.get_axis("player_move_backward", "player_move_forward")
	return Vector2(left_right, back_forward).normalized()

# Returns the result of applying gravity to velocity vector
func apply_gravity(
	velocity: Vector3
	) -> Vector3:	
	# Add gravity to velocity
	velocity.y -= 2
	
	# Clamp to max fall speed
	if velocity.y < -10: velocity.y = -10
	
	return velocity 

# Returns the results of transforming a vector by the inverse of a basis
func get_rel_velocity(
	global_velocity: Vector3, 
	basis: Basis
	) -> Vector3:
	return basis.inverse() * global_velocity

# Returns player movement velocity vector from input vector
func get_move_vel(input: Vector2) -> Vector2:
	return input * 5
