@tool
extends Node3D
class_name BulletSpawner3D

signal bullet_fired(tracer: Node3D, impact_effect: Node3D, collision: Dictionary)
const _BULLET_IMPACT_SCENE := preload("res://common/metal_impact.tscn")
var _shoot_cooldown_remaining := 0.0
var _smoke_cooldown_remaining := 0.0
var _muzzle_flash_cooldown_remaining := 0.0
@export var is_shooting := false
@export var shoot_cooldown_duration := 0.1
@export var inaccuracy := 0.01
@export var bullet_max_distance := 1000.0
@export var exclude: Array[CollisionObject3D] = []
@export var muzzle_flash_curve: Curve
@export var muzzle_flash_lifetime := 0.05
@export var smoke_lerp_speed := 5.0
@export var max_smoke_cooldown_duration := 0.2
@onready var _smoke: GPUParticles3D = %Smoke
@onready var _muzzle_flashes: Array[MeshInstance3D] = [
	%MuzzleFlash1, %MuzzleFlash2, %MuzzleFlash3
]


func _ready() -> void:
	_reset()


func _process(delta: float) -> void:
	var fire := false
	if is_shooting:
		_shoot_cooldown_remaining -= delta
		if _shoot_cooldown_remaining <= 0.0:
			fire = true
	else:
		_smoke_cooldown_remaining -= delta
	if fire:
		_emit_bullet()
		_muzzle_flash_cooldown_remaining = muzzle_flash_lifetime
		_smoke_cooldown_remaining = clampf(
			_smoke_cooldown_remaining + shoot_cooldown_duration,
			0.0,
			max_smoke_cooldown_duration
		)
		_shoot_cooldown_remaining += shoot_cooldown_duration
	else:
		_muzzle_flash_cooldown_remaining -= delta
	_update_smoke(delta)
	_update_muzzle_flash()


func _notification(what: int) -> void:
	match what:
		# Don't want to spam git diffs
		NOTIFICATION_EDITOR_PRE_SAVE:
			_reset()


func _emit_bullet() -> void:
	if Engine.is_editor_hint():
		return
	var global_basis_n := global_basis.orthonormalized()
	var query := PhysicsRayQueryParameters3D.new()
	query.from = global_position
	query.to = global_position + bullet_max_distance * global_basis_n.z
	var pitch := inaccuracy * randf_range(-1.0, 1.0)
	var yaw := inaccuracy * randf_range(-1.0, 1.0)
	query.to = query.to.rotated(global_basis_n.x, pitch)
	query.to = query.to.rotated(global_basis_n.y, yaw)
	query.exclude = []
	for object in exclude:
		query.exclude.push_back(object.get_rid())
	var collision := get_world_3d().direct_space_state.intersect_ray(query)
	var tracer: Tracer3D = Tracer3D.SCENE.instantiate()
	tracer.start = query.from
	tracer.end = collision.position if collision else query.to
	var impact: GPUParticles3D
	if collision:
		impact = _BULLET_IMPACT_SCENE.instantiate()
		impact.position = collision.position
		impact.one_shot = true
		impact.emitting = true
	var roll := randf() * TAU
	for muzzle_flash in _muzzle_flashes:
		muzzle_flash.global_rotate(global_basis_n.z, roll)
	bullet_fired.emit(tracer, impact, collision)


func _update_smoke(delta: float) -> void:
	var emit_smoke := _smoke_cooldown_remaining >= 0.0
	var target_amount_ratio := 1.0 if emit_smoke else 0.0
	_smoke.amount_ratio = lerpf(
		_smoke.amount_ratio, target_amount_ratio, smoke_lerp_speed * delta
	)


func _update_muzzle_flash() -> void:
	for muzzle_flash in _muzzle_flashes:
		var material: StandardMaterial3D = muzzle_flash.material_override
		material.albedo_color.a = muzzle_flash_curve.sample_baked(
			1.0 - _muzzle_flash_cooldown_remaining / muzzle_flash_lifetime
		)


func _reset() -> void:
	_smoke.amount_ratio = 0.0
	for muzzle_flash in _muzzle_flashes:
		var material: StandardMaterial3D = muzzle_flash.material_override
		material.albedo_color.a = 0.0
