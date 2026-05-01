@tool
class_name GravityFieldCylinder
extends GravityField

@export var shape : CylinderShape3D:
	set(value):
		shape = value
		if collision_shape: collision_shape.shape = shape

@onready var collision_shape = %CollisionShape

func _ready():
	if collision_shape: collision_shape.shape = shape

func get_gravity_dir_global(global_position: Vector3) -> Vector3:
	var pos_dif = global_position - self.global_position
	var pos_on_vec = pos_dif.project(self.global_transform.basis.y)
	
	var out = global_position.direction_to(self.global_position + pos_on_vec)
	if invert_gravity:
		out *= -1
	
	return out

func debug_draw():
	if shape:
		var cylinder_transform = global_transform.orthonormalized()
		cylinder_transform.basis.x *= shape.radius
		cylinder_transform.basis.y *= shape.height / 2
		cylinder_transform.basis.z *= shape.radius
		DebugDraw3D.draw_cylinder(cylinder_transform, debug_draw_color)

func _get_configuration_warnings():
	if !shape:
		return ["A shape must be provided for GravityFieldCylinder to function. Please create a shape resource for it"]
