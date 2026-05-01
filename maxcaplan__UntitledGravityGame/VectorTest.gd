@tool
extends Node3D

var max_fall_speed := 10.
var up_dir = Vector3(2, 1, 4).normalized()
var forward_axis : Vector3
var left_axis : Vector3

const velocity = Vector3(-2, -1, -4)

var test_player = Node3D.new()
var test_player_body = MeshInstance3D.new()
var test_player_body_mesh = CapsuleMesh.new()
var test_player_head = MeshInstance3D.new()
var test_player_head_mesh = BoxMesh.new()
var test_player_material = StandardMaterial3D.new()

var labels : Array[Label3D]
var label_texts = ["x", "y", "z"]

@onready var gravity_field_cylinder : GravityField = %GravityFieldCylinder
@onready var test_pos : Node3D = %test_pos

func _ready():
	for i in range(3):
		var label = Label3D.new()
		label.text = label_texts[i] + " axis"
		label.billboard = 2
		labels.append(label)
		add_child(label)
	
	test_player_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	test_player_material.albedo_color = Color(0, 0, 0, 0.5)
	
	test_player_body.mesh = test_player_body_mesh
	test_player_body.material_override = test_player_material
	
	test_player_head_mesh.size = Vector3.ONE * 0.5
	test_player_head.mesh = test_player_head_mesh
	test_player_head.material_override = test_player_material
	test_player_head.position = Vector3(0, 0.5, -0.5)
	
	test_player.add_child(test_player_body)
	test_player.add_child(test_player_head)
	add_child(test_player)
	
	forward_axis = up_dir.cross(Vector3.FORWARD).normalized()
	left_axis = up_dir.cross(forward_axis).normalized()
	
	test_player.transform.basis = Basis(left_axis, up_dir, forward_axis)

func _process(_delta):
	DebugDraw3D.draw_sphere(position, 0.1)
	DebugDraw3D.draw_arrow_line(position, position + up_dir, Color(0,1,0), 0.1)
	DebugDraw3D.draw_arrow_line(position, position + left_axis, Color(1,0,0), 0.1)
	DebugDraw3D.draw_arrow_line(position, position + forward_axis, Color(0,0,1), 0.1)
	
	labels[0].position = position + left_axis * 1.5
	labels[1].position = position + up_dir * 1.5
	labels[2].position = position + forward_axis * 1.5
	
	DebugDraw3D.draw_arrow_line(
		position, 
		position + get_relative_input_vector(test_player.transform.basis), 
		Color(1,1,1), 
		0.1
		)
	#DebugDraw3D.draw_arrow_line(position, position + (-up_dir * max_fall_speed), Color(0,1,1), 0.1)
	
	gravity_field_cylinder.get_gravity_dir_global(test_pos.global_position)

func get_relative_input_vector(basis: Basis) -> Vector3:
	if Engine.is_editor_hint(): return (basis * Vector3.FORWARD).normalized()
	var x_axis = Input.get_axis("player_move_left", "player_move_right")
	var z_axis = -Input.get_axis("player_move_backward", "player_move_forward")
	var input = Vector3(x_axis, 0, z_axis).normalized()
	
	return (basis * input).normalized()

func vector_to_color(vector: Vector3) -> Color:
	var vec = vector.normalized()
	return Color(vec.x, vec.y, vec.z)

func draw_basis(basis: Basis, center: Vector3 = Vector3.ZERO):
	DebugDraw3D.draw_arrow_line(center, center + basis.x, Color(1, 0, 0), 0.1)
	DebugDraw3D.draw_arrow_line(center, center + basis.y, Color(0, 1, 0), 0.1)
	DebugDraw3D.draw_arrow_line(center, center + basis.z, Color(0, 0, 1), 0.1)
	
	DebugDraw3D.draw_arrow_line(center, center + up_dir, Color(1,1,1), 0.1)
