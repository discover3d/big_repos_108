@tool
extends StaticBody3D
class_name Turret3D

signal bullet_fired(tracer: Node3D, impact_effect: Node3D, collision: Dictionary)


@export var is_shooting := false:
	set(value):
		is_shooting = value
		if not is_node_ready():
			await ready
		_bullet_spawner.is_shooting = is_shooting


var target: Vector3:
	set(value):
		target = value
		if not is_node_ready():
			await ready
		_target.global_position = target


@onready var _model: Node3D = $Model
@onready var _target: Node3D = $Target
@onready var _skeleton: Skeleton3D = _model.get_node("%Skeleton3D")
@onready var _spinny_bone: int = _skeleton.find_bone("Spinny")
@onready var _gun_bone: int = _skeleton.find_bone("Gun")
@onready var _bullet_spawner: BulletSpawner3D = _model.get_node(
	"%BulletSpawner3D"
)

func _ready() -> void:
	_bullet_spawner.bullet_fired.connect(bullet_fired.emit)


func _process(delta: float) -> void:
	# Update bone poses so that the gun points at the target

	# Target position in skeleton space
	var target_sk := _skeleton.to_local(_target.global_position)
	var spinny_pose := _skeleton.get_bone_pose(_spinny_bone)
	spinny_pose.basis = Basis.IDENTITY
	# Target position in spinny bone space
	var target_sb := spinny_pose.affine_inverse() * target_sk
	var yaw := -atan2(target_sb.z, target_sb.x) - TAU / 4.0
	spinny_pose.basis = Basis(Vector3.UP, yaw)
	target_sb = spinny_pose.affine_inverse() * target_sk
	var gun_pose := _skeleton.get_bone_pose(_gun_bone)
	gun_pose.basis = Basis.IDENTITY
	# Target position in gun bone space
	var target_gb := gun_pose.affine_inverse() * target_sb
	var pitch := atan2(target_gb.z, target_gb.y)
	gun_pose.basis = Basis(Vector3.RIGHT, pitch)
	_skeleton.set_bone_pose(_spinny_bone, spinny_pose)
	_skeleton.set_bone_pose(_gun_bone, gun_pose)
