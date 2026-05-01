@tool
extends Node3D
class_name PlayerSpawner

func _ready():
	if Engine.is_editor_hint():
		var debug_capsule = MeshInstance3D.new()
		debug_capsule.mesh = SphereMesh.new()
		add_child(debug_capsule)
		
		var debug_head = MeshInstance3D.new()
		var box_mesh = BoxMesh.new()
		box_mesh.size = Vector3.ONE * 0.5
		debug_head.mesh = box_mesh
		debug_head.position = Vector3(0, 0.4, 0.4)
		add_child(debug_head)
