extends Node3D
class_name BulletSpawner3DExampleTarget

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var material: StandardMaterial3D = mesh.material_override
