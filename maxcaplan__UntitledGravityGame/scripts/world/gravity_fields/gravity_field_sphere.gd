@tool
extends GravityField
class_name GravityFieldSphere

@onready var collision_shape = %CollisionShape

@export var shape : SphereShape3D : 
	set(value):
		shape = value
		if collision_shape: collision_shape.shape = shape

func _ready():
	if collision_shape: collision_shape.shape = shape

func get_gravity_dir_global(global_point: Vector3) -> Vector3:
	super(global_point)
	if !shape: return Vector3.ZERO
	return global_point.direction_to(global_position)

func debug_draw():
	if shape and !Engine.is_editor_hint():
		DebugDraw3D.draw_sphere_hd(global_position, shape.radius, debug_draw_color) 

func _get_configuration_warnings():
	if !shape:
		return ["A shape must be provided for GravityFieldSphere to function. Please create a shape resource for it"]
