@tool
extends GravityField
class_name GravityFieldBox

@onready var collision_shape = %CollisionShape

@export var shape : BoxShape3D:
	set(value):
		shape = value
		if collision_shape: collision_shape.shape = shape

@export var gravity_dir := Vector3.DOWN

func _ready():
	if collision_shape: collision_shape.shape = shape

func get_gravity_dir_global(_global_point: Vector3) -> Vector3:
	var rel_grav_dir = (global_transform.basis * gravity_dir).normalized()
	if invert_gravity: rel_grav_dir *= -1
	return rel_grav_dir

func debug_draw():
	DebugDraw3D.draw_arrow_line(
		global_position, 
		global_position + get_gravity_dir_global(position),
		debug_draw_color
		)
	
	if shape and !Engine.is_editor_hint():
		var box_transform = global_transform.orthonormalized()
		box_transform.basis.x *= shape.size.x
		box_transform.basis.y *= shape.size.y
		box_transform.basis.z *= shape.size.z
		DebugDraw3D.draw_box_xf(
			box_transform, 
			debug_draw_color
			)

func _get_configuration_warnings():
	if !shape:
		return ["A shape must be provided for GravityFieldBox to function. Please create a shape resource for it"]
