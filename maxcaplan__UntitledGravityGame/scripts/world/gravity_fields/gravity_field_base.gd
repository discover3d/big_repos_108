extends Area3D
class_name GravityField

@export var gravity_priority : int = 0
@export var gravity_group : int = -1
@export var gravity_multiplier : float = 1.0
@export var invert_gravity : bool = false

@export var disabled := false

@export var debug := false

var entered_timestamp : float

var debug_draw_color := DEFAULT_DEBUG_DRAW_COLOR

const DEFAULT_DEBUG_DRAW_COLOR = Color(0.25, 0.25, 0.75)
const ACTIVE_DEBUG_DRAW_COLOR = Color(0., 1., 0.)

func _process(_delta):
	if !disabled:
		if Engine.is_editor_hint():
			if debug:
				debug_draw()
		else:
			if debug or DebugManager.draw_gravity_fields:
				debug_draw()

# Returns a normalized vector3 for the gravity direction given a global position 
func get_gravity_dir_global(_global_point: Vector3):
	pass

# Draws field debug information to viewport
func debug_draw():
	pass
